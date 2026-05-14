set shell := ["bash", "-uc"]

skill_dir := "skills/themarketer-api-client"
dist_dir  := "dist"
python    := `command -v python3 || command -v python`

# Lists available recipes.
default:
    @just --list

# Installs Python dependencies needed by the validation/packaging scripts.
deps:
    {{python}} -m pip install pyyaml

# Validates skills. With no argument: validates every skill under skills/.
# With an argument: validates only that one (accepts a skill name or a path).
validate skill="":
    #!/usr/bin/env bash
    set -euo pipefail
    validate_one() {
        local path="$1"
        echo "→ Validating $path"
        {{python}} scripts/quick_validate.py "$path"
    }
    if [[ -z "{{skill}}" ]]; then
        failed=0
        while IFS= read -r skill_md; do
            validate_one "$(dirname "$skill_md")" || failed=1
        done < <(find skills -name SKILL.md -type f)
        exit "$failed"
    fi
    path="{{skill}}"
    if [[ ! -d "$path" && -d "skills/$path" ]]; then
        path="skills/$path"
    fi
    validate_one "$path"

# Builds the .skill artifact into dist/ (runs validation first).
package skill=skill_dir out=dist_dir:
    mkdir -p {{out}}
    {{python}} -m scripts.package_skill {{skill}} {{out}}

# Validates + packages — the full local pre-release check.
build skill=skill_dir out=dist_dir: (validate skill) (package skill out)
    @ls -la {{out}}

# Removes built artifacts.
clean:
    rm -rf {{dist_dir}}
