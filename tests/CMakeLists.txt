add_subdirectory(tests/sdk_consumer)

add_executable(plugin_config_tests
    tests/core/PluginConfigTests.cpp
    core/PluginConfig.cpp
)
target_include_directories(plugin_config_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(plugin_config_tests PRIVATE obelisk_sdk stdc++fs)

add_test(NAME PluginConfigTests COMMAND plugin_config_tests)

add_executable(event_manager_tests
    tests/core/EventManagerTests.cpp
    core/EventManager.cpp
    runtime/Logger.cpp
    runtime/RuntimeMarkers.cpp
)
target_include_directories(event_manager_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(event_manager_tests PRIVATE obelisk_sdk fmt::fmt spdlog::spdlog)

add_test(NAME EventManagerTests COMMAND event_manager_tests)

add_executable(process_event_dispatch_tests
    tests/core/ProcessEventDispatchTests.cpp
    hooks/ProcessEventCallGuard.cpp
    hooks/ProcessEventDispatch.cpp
    core/EventManager.cpp
    runtime/Logger.cpp
    runtime/RuntimeMarkers.cpp
)
target_include_directories(process_event_dispatch_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(process_event_dispatch_tests PRIVATE obelisk_sdk fmt::fmt spdlog::spdlog)

add_test(NAME ProcessEventDispatchTests COMMAND process_event_dispatch_tests)

add_executable(logger_tests
    tests/runtime/LoggerTests.cpp
    runtime/Logger.cpp
)
target_include_directories(logger_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(logger_tests PRIVATE fmt::fmt spdlog::spdlog stdc++fs)

add_test(NAME LoggerTests COMMAND logger_tests)

add_executable(chat_event_dispatcher_tests
    tests/core/ChatEventDispatcherTests.cpp
    core/ChatEventDispatcher.cpp
    runtime/Logger.cpp
)
target_include_directories(chat_event_dispatcher_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(chat_event_dispatcher_tests PRIVATE fmt::fmt spdlog::spdlog)

add_test(NAME ChatEventDispatcherTests COMMAND chat_event_dispatcher_tests)

add_executable(structure_event_dispatcher_tests
    tests/core/StructureEventDispatcherTests.cpp
    core/StructureEventDispatcher.cpp
    runtime/Logger.cpp
)
target_include_directories(structure_event_dispatcher_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(structure_event_dispatcher_tests PRIVATE fmt::fmt spdlog::spdlog)

add_test(NAME StructureEventDispatcherTests COMMAND structure_event_dispatcher_tests)

add_executable(structure_aggregate_census_tests
    tests/core/StructureAggregateCensusTests.cpp
    core/StructureAggregateCensus.cpp
)
target_include_directories(structure_aggregate_census_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})

add_test(NAME StructureAggregateCensusTests COMMAND structure_aggregate_census_tests)

add_executable(inventory_policy_event_dispatcher_tests
    tests/core/InventoryPolicyEventDispatcherTests.cpp
    core/InventoryPolicyEventDispatcher.cpp
    runtime/Logger.cpp
)
target_include_directories(inventory_policy_event_dispatcher_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(inventory_policy_event_dispatcher_tests PRIVATE fmt::fmt spdlog::spdlog)

add_test(NAME InventoryPolicyEventDispatcherTests COMMAND inventory_policy_event_dispatcher_tests)

add_executable(item_return_event_dispatcher_tests
    tests/core/ItemReturnEventDispatcherTests.cpp
    core/ItemReturnEventDispatcher.cpp
    runtime/Logger.cpp
)
target_include_directories(item_return_event_dispatcher_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(item_return_event_dispatcher_tests PRIVATE fmt::fmt spdlog::spdlog)

add_test(NAME ItemReturnEventDispatcherTests COMMAND item_return_event_dispatcher_tests)

add_executable(mission_copied_bool_event_dispatcher_tests
    tests/core/MissionCopiedBoolEventDispatcherTests.cpp
    core/MissionCopiedBoolEventDispatcher.cpp
    runtime/Logger.cpp
)
target_include_directories(mission_copied_bool_event_dispatcher_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(mission_copied_bool_event_dispatcher_tests PRIVATE fmt::fmt spdlog::spdlog)

add_test(NAME MissionCopiedBoolEventDispatcherTests COMMAND mission_copied_bool_event_dispatcher_tests)

add_executable(player_principal_event_dispatcher_tests
    tests/core/PlayerPrincipalEventDispatcherTests.cpp
    core/PlayerPrincipalEventDispatcher.cpp
    runtime/Logger.cpp
)
target_include_directories(player_principal_event_dispatcher_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_compile_definitions(player_principal_event_dispatcher_tests
    PRIVATE OBELISK_PLAYER_PRINCIPAL_EVENT_DISPATCHER_ENABLE_TEST_HOOKS=1
)
target_link_libraries(player_principal_event_dispatcher_tests PRIVATE fmt::fmt spdlog::spdlog)

add_test(NAME PlayerPrincipalEventDispatcherTests COMMAND player_principal_event_dispatcher_tests)

add_executable(player_principal_registry_tests
    tests/core/PlayerPrincipalRegistryTests.cpp
    core/PlayerPrincipalRegistry.cpp
)
target_include_directories(player_principal_registry_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_compile_definitions(player_principal_registry_tests
    PRIVATE OBELISK_PLAYER_PRINCIPAL_REGISTRY_ENABLE_TEST_HOOKS=1
)

add_test(NAME PlayerPrincipalRegistryTests COMMAND player_principal_registry_tests)

# Offline suite foundations are private and deliberately not linked into the
# runtime or exported through the SDK until trusted game principals are verified.
add_library(obelisk_suite_store STATIC services/SuiteStore.cpp)
target_include_directories(obelisk_suite_store PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(obelisk_suite_store PRIVATE SQLite::SQLite3 pthread)
add_executable(suite_store_tests tests/core/SuiteStoreTests.cpp)
target_include_directories(suite_store_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(suite_store_tests PRIVATE obelisk_suite_store SQLite::SQLite3 pthread)
add_test(NAME SuiteStoreTests COMMAND suite_store_tests)
add_library(obelisk_suite_command_permissions STATIC services/SuiteCommandPermissions.cpp)
target_include_directories(obelisk_suite_command_permissions PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(obelisk_suite_command_permissions PRIVATE obelisk_suite_store pthread)
add_executable(suite_command_permissions_tests tests/core/SuiteCommandPermissionsTests.cpp)
target_include_directories(suite_command_permissions_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(suite_command_permissions_tests PRIVATE obelisk_suite_command_permissions SQLite::SQLite3 pthread)
add_test(NAME SuiteCommandPermissionsTests COMMAND suite_command_permissions_tests)
add_library(obelisk_suite_item_delivery STATIC services/SuiteItemDelivery.cpp)
target_include_directories(obelisk_suite_item_delivery PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
add_executable(suite_item_delivery_tests tests/core/SuiteItemDeliveryTests.cpp)
target_include_directories(suite_item_delivery_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(suite_item_delivery_tests PRIVATE obelisk_suite_item_delivery obelisk_suite_store SQLite::SQLite3 pthread)
add_test(NAME SuiteItemDeliveryTests COMMAND suite_item_delivery_tests)
set_tests_properties(SuiteCommandPermissionsTests SuiteItemDeliveryTests PROPERTIES TIMEOUT 30)
add_executable(homes_store_tests tests/core/HomesStoreTests.cpp)
target_include_directories(homes_store_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(homes_store_tests PRIVATE obelisk_homes_store SQLite::SQLite3 pthread)
add_test(NAME HomesStoreTests COMMAND homes_store_tests)
add_executable(advanced_chat_router_tests tests/core/AdvancedChatRouterTests.cpp core/AdvancedChatRouter.cpp)
target_include_directories(advanced_chat_router_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(advanced_chat_router_tests PRIVATE pthread)
add_test(NAME AdvancedChatRouterTests COMMAND advanced_chat_router_tests)
add_executable(chat_session_registry_tests tests/core/ChatSessionRegistryTests.cpp)
target_include_directories(chat_session_registry_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR} ${CMAKE_CURRENT_SOURCE_DIR}/include)
target_link_libraries(chat_session_registry_tests PRIVATE obelisk_chat_sessions pthread)
add_test(NAME ChatSessionRegistryTests COMMAND chat_session_registry_tests)

set_tests_properties(SuiteStoreTests PROPERTIES TIMEOUT 30)

add_executable(plugin_manager_tests
    tests/core/PluginManagerTests.cpp
    tests/core/PingPluginIntegrationTests.cpp
    tests/core/EssentialsPluginIntegrationTests.cpp
    tests/core/ShopKitsPluginIntegrationTests.cpp
    tests/core/AdvancedChatPluginIntegrationTests.cpp
    tests/core/CommandSessionIntegrationTests.cpp
    tests/core/WorldToolsPluginIntegrationTests.cpp
    tests/core/HomesPluginIntegrationTests.cpp
    core/ChatEventDispatcher.cpp
    core/CommandDispatcher.cpp
    core/PlayerLifecycleDispatcher.cpp
    core/InventoryPolicyEventDispatcher.cpp
    core/ItemReturnEventDispatcher.cpp
    core/PlayerPrincipalEventDispatcher.cpp
    core/StructureEventDispatcher.cpp
    core/TimerManager.cpp
    core/EventManager.cpp
    core/PluginConfig.cpp
    core/PluginManager.cpp
    runtime/Logger.cpp
    runtime/RuntimeMarkers.cpp
    tests/core/ProcessEventHookStub.cpp
)
target_include_directories(plugin_manager_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR} ${CMAKE_CURRENT_SOURCE_DIR}/extern)
target_compile_definitions(plugin_manager_tests
    PRIVATE OBELISK_PLAYER_PRINCIPAL_EVENT_DISPATCHER_ENABLE_TEST_HOOKS=1
    OBELISK_PING_PLUGIN_PATH="$<TARGET_FILE:oPing>"
    OBELISK_HOMES_PLUGIN_PATH="$<TARGET_FILE:oHomes>"
    OBELISK_WORLD_TOOLS_PLUGIN_PATH="$<TARGET_FILE:oWorldTools>"
    OBELISK_SHOP_KITS_PLUGIN_PATH="$<TARGET_FILE:oShopKits>"
    OBELISK_ADVANCED_CHAT_PLUGIN_PATH="$<TARGET_FILE:oAdvancedChat>"
    OBELISK_ESSENTIALS_PLUGIN_PATH="$<TARGET_FILE:oEssentials>"
)
add_dependencies(plugin_manager_tests oPing oEssentials oShopKits oAdvancedChat oWorldTools oHomes)
target_link_libraries(plugin_manager_tests PRIVATE obelisk_sdk fmt::fmt spdlog::spdlog dl stdc++fs)

add_test(NAME PluginManagerTests COMMAND plugin_manager_tests)

add_executable(owner_execution_gate_tests tests/core/OwnerExecutionGateTests.cpp)
target_include_directories(owner_execution_gate_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(owner_execution_gate_tests PRIVATE obelisk_owner_execution_gate pthread)
add_test(NAME OwnerExecutionGateTests COMMAND owner_execution_gate_tests)

add_executable(plugin_control_tests
    tests/core/PluginControlTests.cpp
    runtime/PluginControl.cpp)
target_include_directories(plugin_control_tests PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR} ${CMAKE_CURRENT_SOURCE_DIR}/extern)
target_link_libraries(plugin_control_tests PRIVATE obelisk_owner_execution_gate pthread)
add_test(NAME PluginControlTests COMMAND plugin_control_tests)
set_tests_properties(PluginControlTests PROPERTIES TIMEOUT 30)

add_executable(owner_execution_callback_gate_tests
    tests/core/OwnerExecutionCallbackGateTests.cpp
    core/ChatEventDispatcher.cpp
    core/InventoryPolicyEventDispatcher.cpp
    core/ItemReturnEventDispatcher.cpp
    core/MissionCopiedBoolEventDispatcher.cpp
    core/PlayerPrincipalEventDispatcher.cpp
    core/StructureEventDispatcher.cpp
    core/EventManager.cpp
    core/TimerManager.cpp
    runtime/Logger.cpp
    runtime/RuntimeMarkers.cpp)
target_include_directories(owner_execution_callback_gate_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(owner_execution_callback_gate_tests PRIVATE
    obelisk_sdk fmt::fmt spdlog::spdlog pthread)
add_test(NAME OwnerExecutionCallbackGateTests COMMAND owner_execution_callback_gate_tests)
set_tests_properties(OwnerExecutionCallbackGateTests PROPERTIES TIMEOUT 30)

add_executable(command_dispatcher_tests
    tests/core/CommandDispatcherTests.cpp
    core/CommandDispatcher.cpp
)
target_include_directories(command_dispatcher_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(command_dispatcher_tests PRIVATE obelisk_sdk pthread)
add_test(NAME CommandDispatcherTests COMMAND command_dispatcher_tests)

add_executable(sdk_command_example_fixture
    tests/sdk_consumer/CommandExampleFixture.cpp
    core/CommandDispatcher.cpp
)
target_include_directories(sdk_command_example_fixture PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(sdk_command_example_fixture PRIVATE obelisk_sdk dl pthread)
add_test(NAME SdkInstalledCommandExample
    COMMAND ${CMAKE_COMMAND}
        -DOBELISK_SOURCE_DIR=${CMAKE_CURRENT_SOURCE_DIR}
        -DOBELISK_BUILD_DIR=${CMAKE_BINARY_DIR}
        -DOBELISK_FIXTURE=$<TARGET_FILE:sdk_command_example_fixture>
        -P ${CMAKE_CURRENT_SOURCE_DIR}/tests/sdk_consumer/CommandExample.cmake
)
set_tests_properties(SdkInstalledCommandExample PROPERTIES TIMEOUT 60 LABELS "sdk_consumer;commands")

add_executable(player_lifecycle_dispatcher_tests
    tests/core/PlayerLifecycleDispatcherTests.cpp
    core/PlayerLifecycleDispatcher.cpp
)
target_include_directories(player_lifecycle_dispatcher_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(player_lifecycle_dispatcher_tests PRIVATE obelisk_sdk pthread)
add_test(NAME PlayerLifecycleDispatcherTests COMMAND player_lifecycle_dispatcher_tests)

add_executable(startup_native_hook_tests
    tests/core/StartupNativeHookTests.cpp
    hooks/StartupNativeHook.cpp
    ue/SafeMemoryRead.cpp
)
target_include_directories(startup_native_hook_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(startup_native_hook_tests PRIVATE pthread)
add_test(NAME StartupNativeHookTests COMMAND startup_native_hook_tests)

add_executable(safe_memory_read_tests tests/core/SafeMemoryReadTests.cpp ue/SafeMemoryRead.cpp)
target_include_directories(safe_memory_read_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
add_test(NAME SafeMemoryReadTests COMMAND safe_memory_read_tests)

add_executable(object_class_validation_tests
    tests/core/ObjectClassValidationTests.cpp
    ue/ObjectClassValidation.cpp
    ue/SafeMemoryRead.cpp
)
target_include_directories(object_class_validation_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
add_test(NAME ObjectClassValidationTests COMMAND object_class_validation_tests)

add_executable(native_chat_text_tests tests/core/NativeChatTextTests.cpp ue/NativeChatText.cpp ue/SafeMemoryRead.cpp)
target_include_directories(native_chat_text_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
add_test(NAME NativeChatTextTests COMMAND native_chat_text_tests)

add_executable(native_player_lifecycle_frame_tests
    tests/core/NativePlayerLifecycleFrameTests.cpp
    hooks/NativeChatHook.cpp
    hooks/StartupNativeHook.cpp
    core/CommandDispatcher.cpp
    core/PlayerLifecycleDispatcher.cpp
    runtime/BinaryIdentity.cpp
    runtime/Logger.cpp
    ue/Memory.cpp
    ue/SafeMemoryRead.cpp
    ue/NativeChatText.cpp
    ue/ObjectClassValidation.cpp
)
target_include_directories(native_player_lifecycle_frame_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(native_player_lifecycle_frame_tests PRIVATE
    obelisk_sdk fmt::fmt spdlog::spdlog OpenSSL::Crypto dl pthread)
add_test(NAME NativePlayerLifecycleFrameTests COMMAND native_player_lifecycle_frame_tests)

add_executable(binary_identity_tests tests/core/BinaryIdentityTests.cpp runtime/BinaryIdentity.cpp)
target_include_directories(binary_identity_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(binary_identity_tests PRIVATE OpenSSL::Crypto)
add_test(NAME BinaryIdentityTests COMMAND binary_identity_tests)

add_executable(timer_manager_tests
    tests/core/TimerManagerTests.cpp
    core/TimerManager.cpp
    runtime/Logger.cpp
)
target_include_directories(timer_manager_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(timer_manager_tests PRIVATE fmt::fmt spdlog::spdlog)

add_test(NAME TimerManagerTests COMMAND timer_manager_tests)

add_executable(abi_layout_tests
    tests/abi/AbiLayoutTests.cpp
)
target_link_libraries(abi_layout_tests PRIVATE obelisk_sdk)

add_test(NAME AbiLayoutTests COMMAND abi_layout_tests)

add_executable(c_abi_layout_tests
    tests/abi/CAbiLayoutTests.c
)
target_link_libraries(c_abi_layout_tests PRIVATE obelisk_sdk)

add_test(NAME CAbiLayoutTests COMMAND c_abi_layout_tests)

add_executable(runtime_reflection_tests
    tests/core/RuntimeReflectionTests.cpp
    ue/RuntimeReflection.cpp
)
target_include_directories(runtime_reflection_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})

add_test(NAME RuntimeReflectionTests COMMAND runtime_reflection_tests)

add_executable(memory_tests
    tests/core/MemoryTests.cpp
    ue/Memory.cpp
    runtime/Logger.cpp
)
target_include_directories(memory_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(memory_tests PRIVATE fmt::fmt spdlog::spdlog)

add_test(NAME MemoryTests COMMAND memory_tests)

add_executable(runtime_marker_tests
    tests/core/RuntimeMarkerTests.cpp
    runtime/RuntimeMarkers.cpp
)
target_include_directories(runtime_marker_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})

add_test(NAME RuntimeMarkerTests COMMAND runtime_marker_tests)

add_executable(process_event_call_guard_tests
    tests/core/ProcessEventCallGuardTests.cpp
    hooks/ProcessEventCallGuard.cpp
)
target_include_directories(process_event_call_guard_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})

add_test(NAME ProcessEventCallGuardTests COMMAND process_event_call_guard_tests)

add_executable(permissions_admin_decision_model_tests
    tests/core/PermissionsAdminDecisionModelTests.cpp
    core/AuthzDecisionModel.cpp
)
target_include_directories(permissions_admin_decision_model_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})

add_test(NAME PermissionsAdminDecisionModelTests COMMAND permissions_admin_decision_model_tests)

add_executable(chat_reflection_tests
    tests/core/ChatReflectionTests.cpp
    ue/ChatReflection.cpp
    ue/RuntimeReflection.cpp
)
target_include_directories(chat_reflection_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})

add_test(NAME ChatReflectionTests COMMAND chat_reflection_tests)

add_executable(buff_reflection_tests
    tests/core/BuffReflectionTests.cpp
    ue/BuffReflection.cpp
    ue/RuntimeReflection.cpp
)
target_include_directories(buff_reflection_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})

add_test(NAME BuffReflectionTests COMMAND buff_reflection_tests)

add_executable(dino_reflection_tests
    tests/core/DinoReflectionTests.cpp
    hooks/ProcessEventDinoReflection.cpp
    ue/DinoReflection.cpp
    ue/RuntimeReflection.cpp
)
target_include_directories(dino_reflection_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})

add_test(NAME DinoReflectionTests COMMAND dino_reflection_tests)

add_executable(process_event_dino_reflection_tests
    tests/core/ProcessEventDinoReflectionTests.cpp
    hooks/ProcessEventDinoReflection.cpp
    ue/DinoReflection.cpp
    ue/RuntimeReflection.cpp
)
target_include_directories(process_event_dino_reflection_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})

add_test(NAME ProcessEventDinoReflectionTests COMMAND process_event_dino_reflection_tests)

add_executable(mission_reflection_tests
    tests/core/MissionReflectionTests.cpp
    ue/MissionReflection.cpp
    ue/RuntimeReflection.cpp
)
target_include_directories(mission_reflection_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})

add_test(NAME MissionReflectionTests COMMAND mission_reflection_tests)

add_executable(process_event_mission_reflection_tests
    tests/core/ProcessEventMissionReflectionTests.cpp
    hooks/ProcessEventMissionReflection.cpp
    core/MissionCopiedBoolEventDispatcher.cpp
    ue/MissionReflection.cpp
    ue/RuntimeReflection.cpp
    runtime/Logger.cpp
)
target_include_directories(process_event_mission_reflection_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(process_event_mission_reflection_tests PRIVATE fmt::fmt spdlog::spdlog)

add_test(NAME ProcessEventMissionReflectionTests COMMAND process_event_mission_reflection_tests)

add_executable(transfer_reflection_tests
    tests/core/TransferReflectionTests.cpp
    ue/TransferReflection.cpp
    ue/RuntimeReflection.cpp
)
target_include_directories(transfer_reflection_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})

add_test(NAME TransferReflectionTests COMMAND transfer_reflection_tests)

add_executable(process_event_transfer_reflection_tests
    tests/core/ProcessEventTransferReflectionTests.cpp
    hooks/ProcessEventTransferReflection.cpp
    ue/TransferReflection.cpp
    ue/RuntimeReflection.cpp
)
target_include_directories(process_event_transfer_reflection_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})

add_test(NAME ProcessEventTransferReflectionTests COMMAND process_event_transfer_reflection_tests)

add_executable(structure_reflection_tests
    tests/core/StructureReflectionTests.cpp
    ue/StructureReflection.cpp
    ue/RuntimeReflection.cpp
)
target_include_directories(structure_reflection_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})

add_test(NAME StructureReflectionTests COMMAND structure_reflection_tests)

add_executable(inventory_reflection_tests
    tests/core/InventoryReflectionTests.cpp
    ue/InventoryReflection.cpp
    ue/RuntimeReflection.cpp
)
target_include_directories(inventory_reflection_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})

add_test(NAME InventoryReflectionTests COMMAND inventory_reflection_tests)

add_executable(item_reflection_tests
    tests/core/ItemReflectionTests.cpp
    ue/ItemReflection.cpp
    ue/RuntimeReflection.cpp
)
target_include_directories(item_reflection_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})

add_test(NAME ItemReflectionTests COMMAND item_reflection_tests)

add_executable(player_principal_lifecycle_reflection_tests
    tests/core/PlayerPrincipalLifecycleReflectionTests.cpp
    ue/PlayerPrincipalLifecycleReflection.cpp
    ue/RuntimeReflection.cpp
)
target_include_directories(player_principal_lifecycle_reflection_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})

add_test(NAME PlayerPrincipalLifecycleReflectionTests COMMAND player_principal_lifecycle_reflection_tests)

add_executable(player_principal_lifecycle_applicator_tests
    tests/core/PlayerPrincipalLifecycleApplicatorTests.cpp
    hooks/ProcessEventPlayerPrincipalLifecycleApplicator.cpp
    hooks/ProcessEventPlayerPrincipalLifecycleCorrelation.cpp
    hooks/ProcessEventPlayerPrincipalLifecycleObserver.cpp
    core/PlayerPrincipalEventDispatcher.cpp
    core/PlayerPrincipalRegistry.cpp
    runtime/Logger.cpp
    ue/PlayerPrincipalLifecycleReflection.cpp
    ue/RuntimeReflection.cpp
)
target_include_directories(player_principal_lifecycle_applicator_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_compile_definitions(player_principal_lifecycle_applicator_tests
    PRIVATE
        OBELISK_PLAYER_PRINCIPAL_REGISTRY_ENABLE_TEST_HOOKS=1
        OBELISK_PLAYER_PRINCIPAL_LIFECYCLE_CORRELATION_ENABLE_TEST_HOOKS=1
)
target_link_libraries(player_principal_lifecycle_applicator_tests PRIVATE fmt::fmt spdlog::spdlog)

add_test(NAME PlayerPrincipalLifecycleApplicatorTests COMMAND player_principal_lifecycle_applicator_tests)

add_executable(process_event_player_principal_lifecycle_observer_tests
    tests/core/ProcessEventPlayerPrincipalLifecycleObserverTests.cpp
    hooks/ProcessEventPlayerPrincipalLifecycleObserver.cpp
    ue/PlayerPrincipalLifecycleReflection.cpp
    ue/RuntimeReflection.cpp
)
target_include_directories(process_event_player_principal_lifecycle_observer_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})

add_test(NAME ProcessEventPlayerPrincipalLifecycleObserverTests COMMAND process_event_player_principal_lifecycle_observer_tests)

add_executable(process_event_item_reflection_tests
    tests/core/ProcessEventItemReflectionTests.cpp
    hooks/ProcessEventItemReflection.cpp
    ue/ItemReflection.cpp
    ue/RuntimeReflection.cpp
)
target_include_directories(process_event_item_reflection_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})

add_test(NAME ProcessEventItemReflectionTests COMMAND process_event_item_reflection_tests)

add_executable(process_event_buff_reflection_tests
    tests/core/ProcessEventBuffReflectionTests.cpp
    hooks/ProcessEventBuffReflection.cpp
    ue/BuffReflection.cpp
    ue/RuntimeReflection.cpp
)
target_include_directories(process_event_buff_reflection_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})

add_test(NAME ProcessEventBuffReflectionTests COMMAND process_event_buff_reflection_tests)

add_executable(process_event_chat_reflection_tests
    tests/core/ProcessEventChatReflectionTests.cpp
    hooks/ProcessEventChatReflection.cpp
    ue/ChatReflection.cpp
    ue/RuntimeReflection.cpp
)
target_include_directories(process_event_chat_reflection_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})

add_test(NAME ProcessEventChatReflectionTests COMMAND process_event_chat_reflection_tests)

add_executable(process_event_inventory_reflection_tests
    tests/core/ProcessEventInventoryReflectionTests.cpp
    hooks/ProcessEventInventoryReflection.cpp
    core/InventoryPolicyEventDispatcher.cpp
    ue/InventoryReflection.cpp
    ue/RuntimeReflection.cpp
    runtime/Logger.cpp
)
target_include_directories(process_event_inventory_reflection_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(process_event_inventory_reflection_tests PRIVATE fmt::fmt spdlog::spdlog)

add_test(NAME ProcessEventInventoryReflectionTests COMMAND process_event_inventory_reflection_tests)

add_executable(process_event_structure_reflection_tests
    tests/core/ProcessEventStructureReflectionTests.cpp
    hooks/ProcessEventCallGuard.cpp
    hooks/ProcessEventDispatch.cpp
    hooks/ProcessEventStructureReflection.cpp
    core/EventManager.cpp
    core/StructureEventDispatcher.cpp
    ue/StructureReflection.cpp
    ue/RuntimeReflection.cpp
    runtime/Logger.cpp
    runtime/RuntimeMarkers.cpp
)
target_include_directories(process_event_structure_reflection_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(process_event_structure_reflection_tests PRIVATE obelisk_sdk fmt::fmt spdlog::spdlog)

add_test(NAME ProcessEventStructureReflectionTests COMMAND process_event_structure_reflection_tests)

add_executable(chat_reflection_benchmark EXCLUDE_FROM_ALL
    tests/perf/ChatReflectionBenchmark.cpp
    hooks/ProcessEventChatReflection.cpp
    ue/ChatReflection.cpp
    ue/RuntimeReflection.cpp
)
target_include_directories(chat_reflection_benchmark PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})

add_executable(item_return_event_dispatcher_benchmark EXCLUDE_FROM_ALL
    tests/perf/ItemReturnEventDispatcherBenchmark.cpp
    core/ItemReturnEventDispatcher.cpp
    runtime/Logger.cpp
)
target_include_directories(item_return_event_dispatcher_benchmark PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(item_return_event_dispatcher_benchmark PRIVATE fmt::fmt spdlog::spdlog)

add_executable(structure_event_dispatcher_benchmark EXCLUDE_FROM_ALL
    tests/perf/StructureEventDispatcherBenchmark.cpp
    core/StructureEventDispatcher.cpp
    runtime/Logger.cpp
)
target_include_directories(structure_event_dispatcher_benchmark PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(structure_event_dispatcher_benchmark PRIVATE fmt::fmt spdlog::spdlog)

add_executable(inventory_policy_event_dispatcher_benchmark EXCLUDE_FROM_ALL
    tests/perf/InventoryPolicyEventDispatcherBenchmark.cpp
    core/InventoryPolicyEventDispatcher.cpp
    runtime/Logger.cpp
)
target_include_directories(inventory_policy_event_dispatcher_benchmark PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(inventory_policy_event_dispatcher_benchmark PRIVATE fmt::fmt spdlog::spdlog)

add_executable(mission_copied_bool_event_dispatcher_benchmark EXCLUDE_FROM_ALL
    tests/perf/MissionCopiedBoolEventDispatcherBenchmark.cpp
    core/MissionCopiedBoolEventDispatcher.cpp
    runtime/Logger.cpp
)
target_include_directories(mission_copied_bool_event_dispatcher_benchmark PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(mission_copied_bool_event_dispatcher_benchmark PRIVATE fmt::fmt spdlog::spdlog)

add_executable(monitor_resource_tests tests/core/MonitorResourceTests.cpp core/PluginConfig.cpp)
target_include_directories(monitor_resource_tests PRIVATE ${CMAKE_CURRENT_SOURCE_DIR} ${CMAKE_CURRENT_SOURCE_DIR}/include ${CMAKE_CURRENT_SOURCE_DIR}/extern)
target_link_libraries(monitor_resource_tests PRIVATE dl)
add_dependencies(monitor_resource_tests oMonitor)
add_test(NAME MonitorResourceTests COMMAND monitor_resource_tests $<TARGET_FILE:oMonitor>)
set_tests_properties(MonitorResourceTests PROPERTIES TIMEOUT 30)
