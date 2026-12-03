# Contributing to Obelisk

Open an issue for a feature proposal or a change to the public SDK. A small bug fix can go straight to a pull request. See [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) for community rules and [SECURITY.md](SECURITY.md) for private vulnerability reports.

## Branches

- `main` carries the user-facing source, examples and documentation for release candidates.
- `dev` carries development and the test suite. Fork from `dev` and open code pull requests against it.
- Start release branches from the current `main` and open release pull requests against it. Select the reviewed source and documentation changes from `dev`. If a commit mixes those changes with tests or development prototypes, carry over the user-facing changes and keep the rest on `dev`.

## Code review

- Keep each pull request focused. Explain the behavior change, link any issue, and give reviewers reproduction or verification steps.
- Follow the surrounding style and use descriptive names. Use comments for ABI, lifetime or synchronization constraints that the code cannot explain by itself. Remove commented-out code and comments that restate an operation.
- Check capabilities and table size before using an optional API slot. Preserve documented ABI layouts, callback lifetimes and instance-based activation.
- Use synthetic fixture values. Keep credentials, server data, private endpoints and generated binaries out of the repository.
- Update the relevant documentation when changing setup, public behavior or an SDK contract.

## Checks

Run these from a checkout of `dev` and include the results in your pull request.

```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=RelWithDebInfo
cmake --build build --parallel
ctest --test-dir build --output-on-failure
python3 -m unittest discover -s scripts -p 'test_obelisk_*.py'
git diff --check
```

For behavior that depends on a dedicated server, report the tested game build and which checks were performed with a connected client.

## Release candidates

Tag the reviewed commit on `main` with a tag such as `v0.1.0-rc.4`. CI builds and verifies the Linux archive using that tag and saves the archive and `SHA256SUMS` together. Use those files for the GitHub pre-release and update the download and matching SDK source links for the new candidate.
