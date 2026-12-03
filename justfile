_default:
    @just --list


# Serve the documentation for this repository
docs:
    @kb-check lint --fix docs
    @mdbook serve

# Job that is run on every commit in CI
ci:
    @kb-check lint docs
    @find docs -name '*.sh' -exec shellcheck {} +
