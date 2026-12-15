#!/bin/sh
# LinkedIn blocks GitHub's addresses: the sources marked host=vps in sources.csv are collected from the VPS (cron, e.g. 0 5,11,17,23 * * *).
# Once: git clone the repo, pip install duckdb python-jobspy awscli, create ~/.radar.env (chmod 600) with R2_ACCOUNT_ID, R2_KEY_ID, R2_SECRET, R2_BUCKET, AWS_ACCESS_KEY_ID, AWS_SECRET_ACCESS_KEY, AWS_DEFAULT_REGION=auto.
cd "$(dirname "$0")" && git pull -q && set -a && . ~/.radar.env && HOST=vps python3 radar.py
