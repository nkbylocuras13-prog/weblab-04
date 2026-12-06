#
# Test `weblab-1` assignment.
#
# Usage:
#
#   hurl --test --insecure --variable site=domain test-apolo.en.hurl
#
# Usage without a DNS Server:
#
#   hurl --test --insecure --variable site=domain --resolve host:port:ip test-apolo.en.hurl
#
# Example:
#
#   hurl --test --insecure --variable site=olimpo.test test-apolo.en.hurl
#
# Example without a DNS Server:
#
#   hurl --test --insecure \
#       --variable site=olimpo.test \
#       --resolve apolo.olimpo.test:443:192.168.57.11 \
#       test-apolo.en.hurl
#
# Author: Fernando Raya
# Email: fraya@ieszaidinvergeles.org
#

GET https://apolo.{{ site }}
HTTP 200

GET https://apolo.{{ site }}/apolo.html
HTTP 200

GET https://apolo.{{ site }}/index.html
HTTP 404
[Asserts]
body contains "Resource not found on apolo.{{ site }}"

GET https://apolo.{{ site }}/404.html
HTTP 404
[Asserts]
body contains "Resource not found on apolo.{{ site }}"