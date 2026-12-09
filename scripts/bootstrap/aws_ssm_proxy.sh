#!/usr/bin/env bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
source "${SCRIPT_DIR}/common.sh"

# renovate: datasource=github-releases depName=qoomon/aws-ssm-ssh-proxy-command
aws_ssm_proxy_version="v1.2.2"
aws_ssm_proxy_url="https://raw.githubusercontent.com/qoomon/aws-ssm-ssh-proxy-command/refs/tags/${aws_ssm_proxy_version}/aws-ssm-ssh-proxy-command.sh"
aws_ssm_proxy_dir="${HOME}/.ssh/aws-ssm-ssh-proxy-command"
aws_ssm_proxy_path="${aws_ssm_proxy_dir}/aws-ssm-ssh-proxy-command.sh"

if ! command -v curl >/dev/null 2>&1; then
    log_warn "curl not found; skipping AWS SSM SSH proxy helper download."
    exit 0
fi

if [[ -x "${aws_ssm_proxy_path}" ]]; then
    tmp_path="$(mktemp)"
    if curl -fsSL "${aws_ssm_proxy_url}" -o "${tmp_path}"; then
        if ! cmp -s "${tmp_path}" "${aws_ssm_proxy_path}"; then
            mv "${tmp_path}" "${aws_ssm_proxy_path}"
            chmod 0755 "${aws_ssm_proxy_path}"
            log_info "AWS SSM SSH proxy helper updated to ${aws_ssm_proxy_version} at ${aws_ssm_proxy_path}"
        fi
    else
        log_warn "could not refresh AWS SSM SSH proxy helper at ${aws_ssm_proxy_path}"
    fi

    rm -f "${tmp_path}"
    exit 0
fi

read -p "Download AWS SSM SSH proxy helper? (y/n) " -n 1
printf '\n'
if [[ ${REPLY} =~ ^[Yy]$ ]]; then
    mkdir -p "${aws_ssm_proxy_dir}"
    curl -fsSL "${aws_ssm_proxy_url}" -o "${aws_ssm_proxy_path}"
    chmod 0755 "${aws_ssm_proxy_path}"
    log_info "AWS SSM SSH proxy helper (${aws_ssm_proxy_version}) downloaded to ${aws_ssm_proxy_path}"
else
    log_skip "AWS SSM SSH proxy helper download not selected."
fi
