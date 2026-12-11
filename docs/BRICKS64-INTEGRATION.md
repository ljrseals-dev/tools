# BRICKS-64 MicroVM integration

## Separation of execution formats

microvm-run launches the Linux/KVM supervisor from BRICKS-64-MicroVM.
It does not replace unkernel and does not claim that VMB1 is WebAssembly.
The existing VMB1 adapter remains a separate bytecode execution path.

## Pinned source

The integration was reviewed against BRICKS-64-MicroVM commit
904df4ac44fe8d106b5dbd9ceaf02acd034a7a07.
This is an external source checkout rather than a Git submodule in this
change, so the source revision is explicit and must be checked out at that
commit before building:

    git clone https://github.com/ljrseals-dev/BRICKS-64-MicroVM.git vendor/bricks64-microvm
    git -C vendor/bricks64-microvm checkout 904df4ac44fe8d106b5dbd9ceaf02acd034a7a07

No network operation is performed by the CLI or Makefile.

## Build

On Linux with CMake 3.22+, a C++20 compiler and the normal build tools:

    make bricks64-build
    make bricks64-test

The bricks64-test target runs the non-guest protocol, system-boundary,
configuration, seccomp and kernel-fragment audit tests. KVM-dependent
determinism/ABI/matrix tests remain separate and require a qualified KVM host.

## Run

Prepare an operator-owned BRICKS-64 config file and a jail-root directory.
The config parser requires absolute, restricted-character paths for kernel
and initrd, and requires both keys. It also validates memory, CPU and PID
limits. Consult the upstream BRICKS-64 config parser for the exact accepted
keys and ranges.

    microvm-run --config /etc/brick64/guest.conf --jail-root /var/lib/brick64/jail

Optional flags:

- --cgroup-dir DIR: existing delegated cgroup v2 directory.
- --report FILE: request a JSON execution report.
- --vmm FILE: override the built supervisor path.

The launcher does not build or download a kernel, initrd, root filesystem,
or configuration. BRICKS-64 itself refuses root execution, requires
/dev/kvm, opens kernel/initrd with no-follow semantics, scrubs its
environment, applies limits, enters namespaces/pivot_root, closes unused
file descriptors and installs seccomp. The launcher delegates those
operations to the upstream supervisor and does not bypass its checks.

## Kernel provenance gate

The upstream kernel build script is offline-only and refuses its current
PIN_REQUIRED source-lock values. Therefore a kernel build is not part of
this integration. Supply only separately reviewed, approved kernel/initrd
artifacts and retain their provenance outside this wrapper. Do not mark a
guest as qualified until source signatures, hashes, config approval and KVM
runtime tests have been verified.

## Test boundaries

The fake-supervisor CLI test checks argument preservation and filesystem
validation only; it does not emulate KVM, boot a guest or establish isolation.
CI compiles the upstream supervisor and runs its non-KVM unit tests. Actual
guest execution remains NOT RUN unless a KVM-capable host runs the approved
integration suite.
