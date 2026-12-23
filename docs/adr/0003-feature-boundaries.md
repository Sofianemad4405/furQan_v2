# ADR 0003. Feature boundaries and resource ownership

- Date 2026-12-23
- Status Accepted

## Context

Several screens duplicated database writes, prayer calculations and playback subscriptions. Splitting files with Dart parts left all the code dependent on one State object. Concurrent bookmark saves could overwrite one another, and a failed alarm refresh could discard existing alerts.

## Decision

Keep the Flutter Bloc and GetIt stack. Register dependencies at startup and expose shared services through the app widget tree. Routes read typed factories from AppRepositories to create a fresh Cubit or verse player. Dispose those objects with the route. Shared services keep their application lifetime.

Domain contracts and types sit outside the data and presentation layers. Repositories own persistence. Views use domain contracts, typed callbacks and renderer assets. Feature presentation files and the root page cannot import data-layer files or GetIt. They leave database, network and repository implementation construction to the data layer or the app composition root.

Prefer self-contained widgets with explicit inputs and callbacks for UI. Extract scheduling, transactions, resource lifetimes and other independently testable behavior into their owning services. Use the shared app theme for controls and keep printed page colors independent.

## Consequences

The [architecture tests](../../test/architecture_test.dart) run with the normal Flutter CI suite. They check import direction, direct access to infrastructure, shared service lookups and shared brand colors and an 800-line review limit for handwritten app files. Two static Quran tables and generated code are exempt. The limit is a review signal. A short file can still mix responsibilities.

Adding a shared service may require changes to both registration and the provider tree. The [composition test](../../test/app/app_repositories_test.dart) exercises production registration and verifies resume notifications stay scoped to subscribers.
