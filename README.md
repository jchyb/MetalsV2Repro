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
`tracer` only depends on pub2, which defines _root_.play.test.Order and the file is able to compile fine. However, when we open `app`, we see that it is not able to find the implicit from `tracer`. This is because tracer fails to compile when used in the sourcepath setting - at this point, we also have pub1 on the classpath, which contains _root_.minim.play, which shadows the import from tracer, causing the issue.