#!/bin/bash
set -euo pipefail

rm -rf layer/python layer/requests-layer.zip
mkdir -p layer/python

python3 -m pip install -r layer/requirements.txt -t layer/python/ \
  --platform manylinux2014_x86_64 \
  --only-binary=:all: \
  --python-version 3.15
# installs all the packages for the lambda

(cd layer && zip -rq requests-layer.zip python)

terraform init
terraform fmt
terraform validate
terraform apply --auto-approve
