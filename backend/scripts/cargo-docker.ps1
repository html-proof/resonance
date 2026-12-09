# Runs cargo inside the official Rust Linux image. Useful on Windows machines
# without the MSVC C++ build tools. Build artefacts and the crate registry are
# kept in named Docker volumes so repeated runs are incremental.
#
#   ./scripts/cargo-docker.ps1 build
#   ./scripts/cargo-docker.ps1 test
#   ./scripts/cargo-docker.ps1 clippy --all-targets '--' -D warnings
#
# Quote '--': PowerShell otherwise treats it as its own end-of-parameters token.
#
# Set $env:RESONANCE_DOCKER_NETWORK to attach the container to a Docker network
# (for tests that need PostgreSQL), and pass DATABASE_URL through $env:DATABASE_URL.
# Plain $args (no param block) so flags such as -D are not parsed as
# PowerShell common parameters (-Debug).
$CargoArgs = $args

$backend = Split-Path -Parent $PSScriptRoot
$network = if ($env:RESONANCE_DOCKER_NETWORK) { $env:RESONANCE_DOCKER_NETWORK } else { "bridge" }
$envArgs = @()
foreach ($name in @("DATABASE_URL", "RUST_LOG", "RUST_BACKTRACE", "GAANAPY_LIVE_URL")) {
    $value = [Environment]::GetEnvironmentVariable($name)
    if ($value) { $envArgs += @("-e", "$name=$value") }
}

docker run --rm `
    --network $network `
    -v "${backend}:/app" `
    -v resonance-cargo-registry:/usr/local/cargo/registry `
    -v resonance-cargo-target:/target `
    -e CARGO_TARGET_DIR=/target `
    -e CARGO_TERM_COLOR=never `
    @envArgs `
    -w /app `
    rust:1-bookworm `
    sh -c "rustup component add clippy rustfmt >/dev/null 2>&1; cargo $($CargoArgs -join ' ')"
exit $LASTEXITCODE
