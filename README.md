# Metals/Bazel IDE minimisation

Minimal reproduction of an IDE issue where Metals V2 fails compilation for sourcepath entries due to shadowing caused by additional dependencies.

## Modules

- **`minim/published`** — two tiny libraries (`pub1`, `pub2`) published to the local Maven repo as `minim:pub1:0.0.1` and `minim:pub2:0.0.1` (use publish-local.sh).
- **`minim/tracer`** - depends on `pub2` (via `@maven`), exposes `play.test.Order`.
- **`minim/other`** — depends on `pub1` (via `@maven`), uses `minim.play.Order`.
- **`minim/app`** — top-level library depending on `tracer` and `other`.

## Setup

```
./setup.sh    # copies pre-built JARs from local-maven-repo/ to ~/.m2
bazel build //...
```

To rebuild and republish the libraries: `./publish-local.sh`

Then, import the project as an MBT project. App will fail to compile in the IDE, with an implicit not found issue.

## Explanation

The issue is with the tracer project:
```
package minim

import play.test.Order
```
Tracer only depends on pub2, which defines _root_.play.test.Order