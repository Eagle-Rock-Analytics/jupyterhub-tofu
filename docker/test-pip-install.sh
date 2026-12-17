#!/bin/sh
set -eu

test_dir="$(mktemp -d /tmp/cae-pip-test.XXXXXX)"
trap 'rm -rf "$test_dir"' EXIT
export HOME="$test_dir/home"
export PYTHONDONTWRITEBYTECODE=1
export PIP_DISABLE_PIP_VERSION_CHECK=1
export PIP_NO_CACHE_DIR=1
mkdir -p "$HOME" "$test_dir/project/climakitae"

cat > "$test_dir/project/setup.py" <<'EOF'
from setuptools import setup
setup(name="climakitae", version="999.0", packages=["climakitae"], install_requires=["setuptools"])
EOF
echo 'marker = "editable"' > "$test_dir/project/climakitae/__init__.py"

python -c 'import site, sys; assert sys.prefix == sys.base_prefix; assert site.ENABLE_USER_SITE'
pip --version
python -m pip --version
pip install --no-index --no-build-isolation -e "$test_dir/project"
python -c 'import climakitae; assert climakitae.marker == "editable", climakitae.__file__'

echo 'marker = "updated"' > "$test_dir/project/climakitae/__init__.py"
python -c 'import climakitae; assert climakitae.marker == "updated", climakitae.__file__'
pip install --user --no-index --no-build-isolation -e "$test_dir/project"
python -c 'import climakitae; assert climakitae.marker == "updated", climakitae.__file__'
pip install --no-index --no-build-isolation "$test_dir/project"
python -c 'import climakitae; assert climakitae.marker == "updated" and "site-packages" in climakitae.__file__, climakitae.__file__'
PYTHONNOUSERSITE=1 python -c 'import climakitae; assert not hasattr(climakitae, "marker")'
