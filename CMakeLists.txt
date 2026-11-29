cmake_minimum_required(VERSION 3.22)
project(Obelisk VERSION 0.1.0 LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

include(GNUInstallDirs)
include(CMakePackageConfigHelpers)
find_package(OpenSSL REQUIRED COMPONENTS Crypto)
find_package(SQLite3 REQUIRED)

set(OBELISK_DEVELOPMENT_LINE "0.1.0-dev")
set(OBELISK_RELEASE_CHANNEL "dev")
set(OBELISK_PUBLIC_API_HEADER "${CMAKE_CURRENT_SOURCE_DIR}/include/obelisk/ObeliskApi.h")

function(obelisk_read_public_abi_version macro_name)
    file(STRINGS "${OBELISK_PUBLIC_API_HEADER}" abi_version_lines
        REGEX "^[ \t]*#define[ \t]+${macro_name}[ \t]+[0-9]+u[ \t]*$")
    list(LENGTH abi_version_lines abi_version_count)
    if(NOT abi_version_count EQUAL 1)
        message(FATAL_ERROR
            "Expected exactly one public ABI version macro ${macro_name} in ${OBELISK_PUBLIC_API_HEADER}")
    endif()

    string(REGEX REPLACE
        "^[ \t]*#define[ \t]+${macro_name}[ \t]+([0-9]+)u[ \t]*$"
        "\\1"
        abi_version
        "${abi_version_lines}")
    set(${macro_name} "${abi_version}" PARENT_SCOPE)
endfunction()

obelisk_read_public_abi_version(OBELISK_API_ABI_VERSION)
obelisk_read_public_abi_version(OBELISK_PLUGIN_METADATA_ABI_VERSION)
obelisk_read_public_abi_version(OBELISK_PLUGIN_INIT_CONTEXT_ABI_VERSION)
obelisk_read_public_abi_version(OBELISK_GAMEPLAY_POLICY_EVENT_ABI_VERSION)
obelisk_read_public_abi_version(OBELISK_RESOURCE_KIND_DESCRIPTOR_ABI_VERSION)
obelisk_read_public_abi_version(OBELISK_GAMEPLAY_POLICY_EVENT_DESCRIPTOR_ABI_VERSION)
obelisk_read_public_abi_version(OBELISK_CHAT_MESSAGE_EVENT_ABI_VERSION)

set(CMAKE_POSITION_INDEPENDENT_CODE ON)

set(OBELISK_TEST_SUITE "${CMAKE_CURRENT_SOURCE_DIR}/tests/CMakeLists.txt")
set(OBELISK_TESTS_DEFAULT OFF)
if(EXISTS "${OBELISK_TEST_SUITE}")
    set(OBELISK_TESTS_DEFAULT ON)
endif()
option(BUILD_TESTING "Build Obelisk development tests" ${OBELISK_TESTS_DEFAULT})
set(SUBHOOK_NO_TESTS ON CACHE BOOL "Disable subhook tests" FORCE)
option(OBELISK_BUILD_EXPERIMENTAL_PLUGINS "Build experimental first-party plugins outside the release scope" OFF)

add_library(obelisk_sdk INTERFACE)
target_include_directories(obelisk_sdk INTERFACE
    $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
    $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>
)

function(obelisk_assert_sdk_interface_only target_name)
    if(NOT TARGET ${target_name})
        message(FATAL_ERROR "Missing SDK target: ${target_name}")
    endif()

    get_target_property(sdk_target_type ${target_name} TYPE)
    if(NOT sdk_target_type STREQUAL "INTERFACE_LIBRARY")
        message(FATAL_ERROR "${target_name} must stay an interface-only SDK target, got: ${sdk_target_type}")
    endif()

    foreach(forbidden_property IN ITEMS
        IMPORTED_IMPLIB
        IMPORTED_IMPLIB_DEBUG
        IMPORTED_IMPLIB_MINSIZEREL
        IMPORTED_IMPLIB_RELEASE
        IMPORTED_IMPLIB_RELWITHDEBINFO
        IMPORTED_LINK_DEPENDENT_LIBRARIES
        IMPORTED_LINK_DEPENDENT_LIBRARIES_DEBUG
        IMPORTED_LINK_DEPENDENT_LIBRARIES_MINSIZEREL
        IMPORTED_LINK_DEPENDENT_LIBRARIES_RELEASE
        IMPORTED_LINK_DEPENDENT_LIBRARIES_RELWITHDEBINFO
        IMPORTED_LOCATION
        IMPORTED_LOCATION_DEBUG
        IMPORTED_LOCATION_MINSIZEREL
        IMPORTED_LOCATION_RELEASE
        IMPORTED_LOCATION_RELWITHDEBINFO
        IMPORTED_OBJECTS
        IMPORTED_OBJECTS_DEBUG
        IMPORTED_OBJECTS_MINSIZEREL
        IMPORTED_OBJECTS_RELEASE
        IMPORTED_OBJECTS_RELWITHDEBINFO
        IMPORTED_SONAME
        IMPORTED_SONAME_DEBUG
        IMPORTED_SONAME_MINSIZEREL
        IMPORTED_SONAME_RELEASE
        IMPORTED_SONAME_RELWITHDEBINFO
        INTERFACE_COMPILE_DEFINITIONS
        INTERFACE_COMPILE_OPTIONS
        INTERFACE_LINK_LIBRARIES
        INTERFACE_LINK_OPTIONS
        INTERFACE_SOURCES
        INTERFACE_SYSTEM_INCLUDE_DIRECTORIES
    )
        get_target_property(forbidden_value ${target_name} ${forbidden_property})
        if(forbidden_value AND NOT forbidden_value STREQUAL "forbidden_value-NOTFOUND")
            message(FATAL_ERROR
                "${target_name} must not expose ${forbidden_property}: ${forbidden_value}")
        endif()
    endforeach()
endfunction()

obelisk_assert_sdk_interface_only(obelisk_sdk)

# Dependencies
include(FetchContent)

# fmt library
FetchContent_Declare(
    fmt
    GIT_REPOSITORY https://github.com/fmtlib/fmt.git
    GIT_TAG        f5e54359df4c26b6230fc61d38aa294581393084
)
FetchContent_MakeAvailable(fmt)

# spdlog library
FetchContent_Declare(
    spdlog
    GIT_REPOSITORY https://github.com/gabime/spdlog.git
    GIT_TAG        7e635fca68d014934b4af8a1cf874f63989352b7
)
FetchContent_MakeAvailable(spdlog)

# subhook library
FetchContent_Declare(
    subhook
    GIT_REPOSITORY https://github.com/wyrover/subhook.git
    GIT_TAG        568d2e5a5d6013907e8008857968906b33ef3b7d
)
FetchContent_MakeAvailable(subhook)

# Private admission/lifetime barrier shared by runtime and focused fixtures.
# It is deliberately absent from the installed public SDK interface.
add_library(obelisk_chat_sessions STATIC core/ChatSessionRegistry.cpp)
target_include_directories(obelisk_chat_sessions PRIVATE ${CMAKE_CURRENT_SOURCE_DIR} ${CMAKE_CURRENT_SOURCE_DIR}/include)
target_link_libraries(obelisk_chat_sessions PRIVATE pthread)

add_library(obelisk_owner_execution_gate STATIC core/OwnerExecutionGate.cpp)
target_include_directories(obelisk_owner_execution_gate PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(obelisk_owner_execution_gate PRIVATE pthread)
set_target_properties(obelisk_owner_execution_gate PROPERTIES
    CXX_VISIBILITY_PRESET hidden VISIBILITY_INLINES_HIDDEN 1)

add_library(obelisk SHARED
    loader/Bootstrap.cpp
    runtime/Logger.cpp
    runtime/RuntimeMarkers.cpp
    runtime/BinaryIdentity.cpp
    runtime/PluginControl.cpp
    ue/Memory.cpp
    ue/SafeMemoryRead.cpp
    ue/NativeChatText.cpp
    ue/ObjectClassValidation.cpp
    ue/BuffReflection.cpp
    ue/ChatReflection.cpp
    ue/DinoReflection.cpp
    ue/ItemReflection.cpp
    ue/InventoryReflection.cpp
    ue/StructureReflection.cpp
    ue/PlayerPrincipalLifecycleReflection.cpp
    ue/RuntimeReflection.cpp
    ue/ReflectionScanner.cpp
    hooks/HookManager.cpp
    hooks/StartupNativeHook.cpp
    hooks/NativeChatHook.cpp
    hooks/ProcessEventCallGuard.cpp
    hooks/ProcessEventDispatch.cpp
    hooks/ProcessEventBuffReflection.cpp
    hooks/ProcessEventChatReflection.cpp
    hooks/ProcessEventDinoReflection.cpp
    hooks/ProcessEventInventoryReflection.cpp
    hooks/ProcessEventItemReflection.cpp
    hooks/ProcessEventPlayerPrincipalLifecycleApplicator.cpp
    hooks/ProcessEventPlayerPrincipalLifecycleCorrelation.cpp
    hooks/ProcessEventPlayerPrincipalLifecycleObserver.cpp
    hooks/ProcessEventStructureReflection.cpp
    hooks/ProcessEventHook.cpp
    core/ChatEventDispatcher.cpp
    core/CommandDispatcher.cpp
    core/PlayerLifecycleDispatcher.cpp
    core/InventoryPolicyEventDispatcher.cpp
    core/ItemReturnEventDispatcher.cpp
    core/PlayerPrincipalEventDispatcher.cpp
    core/PlayerPrincipalRegistry.cpp
    core/StructureAggregateCensus.cpp
    core/StructureEventDispatcher.cpp
    core/TimerManager.cpp
    core/EventManager.cpp
    core/PluginConfig.cpp
    core/PluginManager.cpp
)

target_include_directories(obelisk PUBLIC ${CMAKE_CURRENT_SOURCE_DIR})
target_include_directories(obelisk PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/extern)
target_link_libraries(obelisk PRIVATE obelisk_sdk fmt::fmt spdlog::spdlog subhook dl pthread stdc++fs OpenSSL::Crypto)

set_target_properties(obelisk PROPERTIES CXX_VISIBILITY_PRESET hidden)
set_target_properties(obelisk PROPERTIES VISIBILITY_INLINES_HIDDEN 1)
set_target_properties(obelisk PROPERTIES BUILD_RPATH "\$ORIGIN")
set_target_properties(obelisk PROPERTIES INSTALL_RPATH "\$ORIGIN")

add_library(obelisk_homes_store STATIC services/HomesStore.cpp)
target_include_directories(obelisk_homes_store PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(obelisk_homes_store PRIVATE SQLite::SQLite3 pthread)

add_subdirectory(plugins/oBaseEvents)
add_subdirectory(plugins/oPing)
add_subdirectory(plugins/oMonitor)
add_subdirectory(plugins/oEssentials)
add_subdirectory(plugins/oShopKits)
add_subdirectory(plugins/oAdvancedChat)
add_subdirectory(plugins/oWorldTools)
add_subdirectory(plugins/oHomes)
add_subdirectory(plugins/oProcessTimer)
add_subdirectory(plugins/oDescriptorCatalog)
if(OBELISK_BUILD_EXPERIMENTAL_PLUGINS)
    add_subdirectory(plugins/oPolicyAudit)
    add_subdirectory(plugins/oChatLogger)
    add_subdirectory(plugins/oChatAudit)
endif()

install(TARGETS obelisk
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    COMPONENT Runtime
)

install(TARGETS obelisk_sdk
    EXPORT ObeliskTargets
    COMPONENT SDK
)

install(FILES include/obelisk/ObeliskApi.h include/obelisk/ObeliskCommandApi.h
    include/obelisk/ObeliskPlayerLifecycleApi.h include/obelisk/ObeliskChatSessionApi.h
    DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}/obelisk
    COMPONENT SDK
)

install(EXPORT ObeliskTargets
    NAMESPACE Obelisk::
    FILE ObeliskTargets.cmake
    DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/Obelisk
    COMPONENT SDK
)

configure_package_config_file(
    cmake/ObeliskConfig.cmake.in
    ${CMAKE_CURRENT_BINARY_DIR}/ObeliskConfig.cmake
    INSTALL_DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/Obelisk
)

set(OBELISK_CONFIG_GUARDRAILS_CONTENT [=[
if(NOT Obelisk_FIND_VERSION)
    set(Obelisk_FOUND FALSE)
    set(Obelisk_NOT_FOUND_MESSAGE
        "Obelisk SDK package-shape requires an explicit non-EXACT version request with COMPONENTS SDK.")
    return()
endif()

if(Obelisk_FIND_VERSION_EXACT)
    set(Obelisk_FOUND FALSE)
    set(Obelisk_NOT_FOUND_MESSAGE
        "Obelisk SDK package-shape does not satisfy EXACT stable-version requests.")
    return()
endif()

if(NOT Obelisk_FIND_COMPONENTS)
    set(Obelisk_FOUND FALSE)
    set(Obelisk_NOT_FOUND_MESSAGE
        "Obelisk SDK package-shape requires find_package(... COMPONENTS SDK).")
    return()
endif()

foreach(_obelisk_requested_component IN LISTS Obelisk_FIND_COMPONENTS)
    if(NOT _obelisk_requested_component STREQUAL "SDK")
        set(Obelisk_${_obelisk_requested_component}_FOUND FALSE)
        set(Obelisk_FOUND FALSE)
        set(Obelisk_NOT_FOUND_MESSAGE
            "Unsupported Obelisk component '${_obelisk_requested_component}'; only SDK is installed.")
        return()
    endif()
endforeach()
unset(_obelisk_requested_component)

set(Obelisk_SDK_BLOCKER_PROMOTION_COUNT 0)
set(Obelisk_SDK_BLOCKER_PROMOTION_TOTAL 12)
set(Obelisk_P0_DEPENDENCY_COUNT 0)
set(Obelisk_P0_DEPENDENCY_TOTAL 4)
set(Obelisk_ACTIVE_COMPLETION_BLOCKER "approved_runtime_evidence_missing")
set(Obelisk_FIND_PACKAGE_SDK_PACKAGE_SHAPE_ONLY TRUE)
set(Obelisk_EXACT_VERSION_REQUESTS_ALLOWED FALSE)
set(Obelisk_FIND_PACKAGE_VERSION_IS_STABLE_SDK_CLAIM FALSE)
set(Obelisk_FIND_PACKAGE_SDK_IS_PUBLIC_PACKAGE_READINESS FALSE)
set(Obelisk_FIND_PACKAGE_SDK_IS_V1_COMPLETION_EVIDENCE FALSE)
]=])
set(OBELISK_CONFIG_REQUIRED_NON_CLAIM_MARKERS
    [=[set(Obelisk_INSTALLED_SDK_PACKAGE_SHAPE_STATUS "package-shape-evidence-only")]=]
    [=[set(Obelisk_RUNTIME_READINESS_CLAIM_ALLOWED FALSE)]=]
    [=[set(Obelisk_RUNTIME_LIVE_OP_APPROVAL_ALLOWED FALSE)]=]
    [=[set(Obelisk_PLUGIN_HUB_PUBLICATION_ALLOWED FALSE)]=]
    [=[set(Obelisk_PLUGIN_HUB_READINESS_CLAIM_ALLOWED FALSE)]=]
    [=[set(Obelisk_SUPPORT_TIER_ACTIVATION_ALLOWED FALSE)]=]
    [=[set(Obelisk_V1_COMPLETION_CLAIM_ALLOWED FALSE)]=]
    [=[set(Obelisk_PUBLIC_MODULE_SDK_COVERAGE_CLAIM_ALLOWED FALSE)]=]
    [=[set(Obelisk_PRODUCTION_STABLE_SDK_CLAIM_ALLOWED FALSE)]=]
    [=[set(Obelisk_SDK_BLOCKER_PROMOTION_COUNT 0)]=]
    [=[set(Obelisk_SDK_BLOCKER_PROMOTION_TOTAL 12)]=]
    [=[set(Obelisk_P0_DEPENDENCY_COUNT 0)]=]
    [=[set(Obelisk_P0_DEPENDENCY_TOTAL 4)]=]
    [=[set(Obelisk_ACTIVE_COMPLETION_BLOCKER "approved_runtime_evidence_missing")]=]
    [=[set(Obelisk_FIND_PACKAGE_SDK_PACKAGE_SHAPE_ONLY TRUE)]=]
    [=[set(Obelisk_EXACT_VERSION_REQUESTS_ALLOWED FALSE)]=]
    [=[set(Obelisk_FIND_PACKAGE_VERSION_IS_STABLE_SDK_CLAIM FALSE)]=]
    [=[set(Obelisk_FIND_PACKAGE_SDK_IS_PUBLIC_PACKAGE_READINESS FALSE)]=]
    [=[set(Obelisk_FIND_PACKAGE_SDK_IS_V1_COMPLETION_EVIDENCE FALSE)]=]
)
set(OBELISK_CONFIG_TARGETS_INCLUDE_LINE [=[include("${CMAKE_CURRENT_LIST_DIR}/ObeliskTargets.cmake")]=])
file(READ ${CMAKE_CURRENT_BINARY_DIR}/ObeliskConfig.cmake OBELISK_CONFIG_CONTENT)
string(FIND
    "${OBELISK_CONFIG_CONTENT}"
    "${OBELISK_CONFIG_TARGETS_INCLUDE_LINE}"
    OBELISK_CONFIG_TARGETS_INCLUDE_INDEX
)
if(OBELISK_CONFIG_TARGETS_INCLUDE_INDEX EQUAL -1)
    message(FATAL_ERROR "ObeliskConfig.cmake target include marker was not found")
endif()
string(REPLACE
    "${OBELISK_CONFIG_TARGETS_INCLUDE_LINE}"
    "${OBELISK_CONFIG_GUARDRAILS_CONTENT}\ninclude(\"\${CMAKE_CURRENT_LIST_DIR}/ObeliskTargets.cmake\")"
    OBELISK_CONFIG_CONTENT
    "${OBELISK_CONFIG_CONTENT}"
)
foreach(obelisk_config_required_non_claim_marker IN LISTS OBELISK_CONFIG_REQUIRED_NON_CLAIM_MARKERS)
    string(FIND
        "${OBELISK_CONFIG_CONTENT}"
        "${obelisk_config_required_non_claim_marker}"
        OBELISK_CONFIG_REQUIRED_NON_CLAIM_MARKER_INDEX
    )
    if(OBELISK_CONFIG_REQUIRED_NON_CLAIM_MARKER_INDEX EQUAL -1)
        message(FATAL_ERROR
            "Generated ObeliskConfig.cmake missed package-shape non-claim marker: "
            "${obelisk_config_required_non_claim_marker}")
    endif()
endforeach()
file(WRITE ${CMAKE_CURRENT_BINARY_DIR}/ObeliskConfig.cmake "${OBELISK_CONFIG_CONTENT}")

set(OBELISK_CONFIG_VERSION_CONTENT [=[
set(PACKAGE_VERSION "@PROJECT_VERSION@")
set(PACKAGE_VERSION_COMPATIBLE FALSE)
set(PACKAGE_VERSION_EXACT FALSE)
set(PACKAGE_VERSION_UNSUITABLE FALSE)

if(NOT PACKAGE_FIND_VERSION)
    set(PACKAGE_VERSION_UNSUITABLE TRUE)
    return()
endif()

if(PACKAGE_FIND_VERSION_EXACT)
    set(PACKAGE_VERSION_UNSUITABLE TRUE)
    return()
endif()

if(PACKAGE_FIND_VERSION_MAJOR EQUAL @PROJECT_VERSION_MAJOR@ AND
       PACKAGE_FIND_VERSION_MINOR EQUAL @PROJECT_VERSION_MINOR@ AND
       NOT PACKAGE_FIND_VERSION VERSION_GREATER PACKAGE_VERSION)
    set(PACKAGE_VERSION_COMPATIBLE TRUE)
endif()
]=])
string(CONFIGURE "${OBELISK_CONFIG_VERSION_CONTENT}" OBELISK_CONFIG_VERSION_CONTENT @ONLY)
file(WRITE
    ${CMAKE_CURRENT_BINARY_DIR}/ObeliskConfigVersion.cmake
    "${OBELISK_CONFIG_VERSION_CONTENT}"
)

install(FILES
    ${CMAKE_CURRENT_BINARY_DIR}/ObeliskConfig.cmake
    ${CMAKE_CURRENT_BINARY_DIR}/ObeliskConfigVersion.cmake
    DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/Obelisk
    COMPONENT SDK
)

if(BUILD_TESTING)
    if(NOT EXISTS "${OBELISK_TEST_SUITE}")
        message(FATAL_ERROR "Development tests are available on the dev branch.")
    endif()
    enable_testing()
    include("${OBELISK_TEST_SUITE}")
endif()

get_property(obelisk_private_targets DIRECTORY PROPERTY BUILDSYSTEM_TARGETS)
foreach(obelisk_private_target IN LISTS obelisk_private_targets)
    get_target_property(obelisk_private_sources ${obelisk_private_target} SOURCES)
    foreach(obelisk_private_source IN LISTS obelisk_private_sources)
        if(obelisk_private_source MATCHES "core/(.*Dispatcher|EventManager|TimerManager)\\.cpp$")
            target_link_libraries(${obelisk_private_target} PRIVATE obelisk_owner_execution_gate obelisk_chat_sessions)
            break()
        endif()
    endforeach()
endforeach()
