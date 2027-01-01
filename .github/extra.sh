#!/bin/bash
# Print the two pages that Edge printed, and show what a reader finds.
B="$HOME/.local/bin/blood-browser"; rc=0
pip install -q pypdf==6.1.0 --break-system-packages 2>&1 | tail -1; sudo apt-get install -y -qq qpdf >/dev/null 2>&1
REPO=$PWD; mkdir -p /tmp/x; cd /tmp/x
echo 'PCFkb2N0eXBlIGh0bWw+PGh0bWwgbGFuZz0iZW4iPjx0aXRsZT5UPC90aXRsZT48Ym9keT4KPGgxPkhlYWQ8L2gxPgo8dWw+PGxpPm9uZTx1bD48bGk+bmVzdGVkPC9saT48L3VsPjwvbGk+PGxpPnR3byA8YSBocmVmPSJodHRwczovL2V4YW1wbGUuY29tLyI+bGluayB0ZXh0PC9hPiB0YWlsPC9saT48bGk+PC9saT48L3VsPgo8b2w+PGxpPmZpcnN0PHA+cGFyYTwvcD48L2xpPjxsaT48YSBocmVmPSIjeCI+PGltZyBhbHQ9ImluIGxpbmsiIHdpZHRoPTIwIGhlaWdodD0yMCBzcmM9ImRhdGE6aW1hZ2Uvc3ZnK3htbCwlM0NzdmcgeG1sbnM9J2h0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnJyUzRSUzQ3JlY3Qgd2lkdGg9JzIwJyBoZWlnaHQ9JzIwJy8lM0UlM0Mvc3ZnJTNFIj48L2E+PC9saT48L29sPgo8dWwgc3R5bGU9Imxpc3Qtc3R5bGU6bm9uZSI+PGxpPnBsYWluPC9saT48L3VsPgo8ZGl2PjxsaT5vcnBoYW4gbGk8L2xpPjwvZGl2Pgo8bWVudT48bGk+bWVudSBpdGVtPC9saT48L21lbnU+CjxwIGlkPXg+UGFyYSB3aXRoIDxpbWcgYWx0PSJaYcW8w7PFgsSHIPCfmYIgKHgpIiB3aWR0aD0iNjAiIGhlaWdodD0iNTAiIHNyYz0iZGF0YTppbWFnZS9zdmcreG1sLCUzQ3N2ZyB4bWxucz0naHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmcnJTNFJTNDcmVjdCB3aWR0aD0nNjAnIGhlaWdodD0nNTAnLyUzRSUzQy9zdmclM0UiPiBpbmxpbmU8L3A+CjxpbWcgYWx0PSIiIHdpZHRoPTMwIGhlaWdodD0zMCBzcmM9ImRhdGE6aW1hZ2Uvc3ZnK3htbCwlM0NzdmcgeG1sbnM9J2h0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnJyUzRSUzQ3JlY3Qgd2lkdGg9JzMwJyBoZWlnaHQ9JzMwJy8lM0UlM0Mvc3ZnJTNFIj4KPGltZyB3aWR0aD0zMSBoZWlnaHQ9MzEgc3JjPSJkYXRhOmltYWdlL3N2Zyt4bWwsJTNDc3ZnIHhtbG5zPSdodHRwOi8vd3d3LnczLm9yZy8yMDAwL3N2ZyclM0UlM0NyZWN0IHdpZHRoPSczMCcgaGVpZ2h0PSczMCcvJTNFJTNDL3N2ZyUzRSI+CjxpbWcgdGl0bGU9InRpdGxlZCIgd2lkdGg9MzIgaGVpZ2h0PTMyIHNyYz0iZGF0YTppbWFnZS9zdmcreG1sLCUzQ3N2ZyB4bWxucz0naHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmcnJTNFJTNDcmVjdCB3aWR0aD0nMzAnIGhlaWdodD0nMzAnLyUzRSUzQy9zdmclM0UiPgo8aW1nIGFsdD0icG5nIiB3aWR0aD0zMyBoZWlnaHQ9MzMgc3JjPSJkYXRhOmltYWdlL3BuZztiYXNlNjQsaVZCT1J3MEtHZ29BQUFBTlNVaEVVZ0FBQUFFQUFBQUJDQVlBQUFBZkZjU0pBQUFBRFVsRVFWUjQybU5rK005UUR3QURoZ0dBV2pSOWF3QUFBQUJKUlU1RXJrSmdnZz09Ij4KPGltZyBhbHQ9ImFyaWEgaGlkIiBhcmlhLWhpZGRlbj10cnVlIHdpZHRoPTM0IGhlaWdodD0zNCBzcmM9ImRhdGE6aW1hZ2UvcG5nO2Jhc2U2NCxpVkJPUncwS0dnb0FBQUFOU1VoRVVnQUFBQUVBQUFBQkNBWUFBQUFmRmNTSkFBQUFEVWxFUVZSNDJtTmsrTTlRRHdBRGhnR0FXalI5YXdBQUFBQkpSVTVFcmtKZ2dnPT0iPgo8aW1nIGFsdD0icm9sZWQiIHJvbGU9cHJlc2VudGF0aW9uIHdpZHRoPTM0IGhlaWdodD0zNCBzcmM9ImRhdGE6aW1hZ2UvcG5nO2Jhc2U2NCxpVkJPUncwS0dnb0FBQUFOU1VoRVVnQUFBQUVBQUFBQkNBWUFBQUFmRmNTSkFBQUFEVWxFUVZSNDJtTmsrTTlRRHdBRGhnR0FXalI5YXdBQUFBQkpSVTVFcmtKZ2dnPT0iPgo8aW1nIGFsdD0iYSIgYXJpYS1sYWJlbD0ibGFiZWxsZWQiIHdpZHRoPTM0IGhlaWdodD0zNCBzcmM9ImRhdGE6aW1hZ2UvcG5nO2Jhc2U2NCxpVkJPUncwS0dnb0FBQUFOU1VoRVVnQUFBQUVBQUFBQkNBWUFBQUFmRmNTSkFBQUFEVWxFUVZSNDJtTmsrTTlRRHdBRGhnR0FXalI5YXdBQUFBQkpSVTVFcmtKZ2dnPT0iPgo8aW1nIGFsdD0ibWlzc2luZyBvbmUiIHdpZHRoPTE1MCBoZWlnaHQ9NDAgc3JjPSJkYXRhOmltYWdlL3BuZztiYXNlNjQsQUFBQSI+CjxmaWd1cmU+PGltZyBhbHQ9ImZpZ3VyZWQiIHdpZHRoPTM1IGhlaWdodD0zNSBzcmM9ImRhdGE6aW1hZ2UvcG5nO2Jhc2U2NCxpVkJPUncwS0dnb0FBQUFOU1VoRVVnQUFBQUVBQUFBQkNBWUFBQUFmRmNTSkFBQUFEVWxFUVZSNDJtTmsrTTlRRHdBRGhnR0FXalI5YXdBQUFBQkpSVTVFcmtKZ2dnPT0iPjxmaWdjYXB0aW9uPmNhcDwvZmlnY2FwdGlvbj48L2ZpZ3VyZT4KPHN2ZyB3aWR0aD0zMCBoZWlnaHQ9MzAgYXJpYS1sYWJlbD0iaW5saW5lIHN2ZyI+PHJlY3Qgd2lkdGg9MzAgaGVpZ2h0PTMwIC8+PC9zdmc+Cjxzdmcgd2lkdGg9MzAgaGVpZ2h0PTMwPjx0aXRsZT5zdmcgdGl0bGVkPC90aXRsZT48cmVjdCB3aWR0aD0zMCBoZWlnaHQ9MzAgLz48L3N2Zz4KPHA+PGEgaHJlZj0iL3JlbCI+cmVsIDxiPmJvbGQ8L2I+IHdyYXBzIDxicj5zZWNvbmQgbGluZTwvYT4gPGEgbmFtZT1xPmFuY2hvciBubyBocmVmPC9hPiA8YSBocmVmPSIiPmVtcHR5IGhyZWY8L2E+IDxhIGhyZWY9ImphdmFzY3JpcHQ6dm9pZCAwIj5qczwvYT48L3A+CjxhIGhyZWY9Imh0dHBzOi8vYmxvY2suZXhhbXBsZS8iPjxoMj5CbG9jayBoZWFkPC9oMj48cD5ibG9jayBwYXJhPC9wPjwvYT4KPHA+YmVmb3JlIDxpbnB1dCB0eXBlPWltYWdlIGFsdD0iaW5wdXQgaW1nIiB3aWR0aD0yMCBoZWlnaHQ9MjAgc3JjPSJkYXRhOmltYWdlL3BuZztiYXNlNjQsaVZCT1J3MEtHZ29BQUFBTlNVaEVVZ0FBQUFFQUFBQUJDQVlBQUFBZkZjU0pBQUFBRFVsRVFWUjQybU5rK005UUR3QURoZ0dBV2pSOWF3QUFBQUJKUlU1RXJrSmdnZz09Ij4gYWZ0ZXI8L3A+CjxhIGhyZWY9Imh0dHBzOi8vZW1wdHkuZXhhbXBsZS8iIHN0eWxlPSJkaXNwbGF5OmJsb2NrO2hlaWdodDoyMHB4Ij48L2E+CjxvbD48bGk+PGEgaHJlZj0iaHR0cHM6Ly9wLmV4YW1wbGUvIj5wYWdlIG9uZTxicj48c3BhbiBzdHlsZT0iZGlzcGxheTpibG9jazticmVhay1iZWZvcmU6cGFnZSI+cGFnZSB0d288L3NwYW4+PC9hPjwvbGk+PC9vbD4KPGltZyBzdHlsZT0ib3BhY2l0eTouNSIgYWx0PSJmYWRlZCIgd2lkdGg9MzMgaGVpZ2h0PTMzIHNyYz0iZGF0YTppbWFnZS9wbmc7YmFzZTY0LGlWQk9SdzBLR2dvQUFBQU5TVWhFVWdBQUFBRUFBQUFCQ0FZQUFBQWZGY1NKQUFBQURVbEVRVlI0Mm1OaytNOVFEd0FEaGdHQVdqUjlhd0FBQUFCSlJVNUVya0pnZ2c9PSI+Cg==' | base64 -d > ref.html
echo 'PCFkb2N0eXBlIGh0bWw+PG1ldGEgY2hhcnNldD11dGY4PjxodG1sIGxhbmc9ZW4+PHRpdGxlPlQ8L3RpdGxlPjxib2R5IHN0eWxlPSJmb250LXNpemU6MTBweCI+PHAgaWQ9bDE+bGFiIG9uZTwvcD48cCBpZD1sMiBoaWRkZW4+bGFiIHR3bzwvcD48aDE+azwvaDE+PGltZyBhbHQ9IiIgdGl0bGU9IlQxIiB3aWR0aD0zMCBoZWlnaHQ9MzAgc3JjPSJkYXRhOmltYWdlL3BuZztiYXNlNjQsaVZCT1J3MEtHZ29BQUFBTlNVaEVVZ0FBQUFFQUFBQUJDQVlBQUFBZkZjU0pBQUFBRFVsRVFWUjQybU5rK005UUR3QURoZ0dBV2pSOWF3QUFBQUJKUlU1RXJrSmdnZz09Ij48IS0tIC0tPjxoMT5rPC9oMT48aW1nIGFsdD0iICIgd2lkdGg9MzAgaGVpZ2h0PTMwIHNyYz0iZGF0YTppbWFnZS9wbmc7YmFzZTY0LGlWQk9SdzBLR2dvQUFBQU5TVWhFVWdBQUFBRUFBQUFCQ0FZQUFBQWZGY1NKQUFBQURVbEVRVlI0Mm1OaytNOVFEd0FEaGdHQVdqUjlhd0FBQUFCSlJVNUVya0pnZ2c9PSI+PCEtLSAtLT48aDE+azwvaDE+PGltZyBhbHQ9IiAgc3AgIGFjZWQgIiB3aWR0aD0zMCBoZWlnaHQ9MzAgc3JjPSJkYXRhOmltYWdlL3BuZztiYXNlNjQsaVZCT1J3MEtHZ29BQUFBTlNVaEVVZ0FBQUFFQUFBQUJDQVlBQUFBZkZjU0pBQUFBRFVsRVFWUjQybU5rK005UUR3QURoZ0dBV2pSOWF3QUFBQUJKUlU1RXJrSmdnZz09Ij48IS0tIC0tPjxoMT5rPC9oMT48aW1nIGFsdD0iQTIiIHRpdGxlPSJUMiIgd2lkdGg9MzAgaGVpZ2h0PTMwIHNyYz0iZGF0YTppbWFnZS9wbmc7YmFzZTY0LGlWQk9SdzBLR2dvQUFBQU5TVWhFVWdBQUFBRUFBQUFCQ0FZQUFBQWZGY1NKQUFBQURVbEVRVlI0Mm1OaytNOVFEd0FEaGdHQVdqUjlhd0FBQUFCSlJVNUVya0pnZ2c9PSI+PCEtLSAtLT48aDE+azwvaDE+PGltZyBhbHQ9IkEzIiBhcmlhLWxhYmVsbGVkYnk9ImwxIGwyIiB3aWR0aD0zMCBoZWlnaHQ9MzAgc3JjPSJkYXRhOmltYWdlL3BuZztiYXNlNjQsaVZCT1J3MEtHZ29BQUFBTlNVaEVVZ0FBQUFFQUFBQUJDQVlBQUFBZkZjU0pBQUFBRFVsRVFWUjQybU5rK005UUR3QURoZ0dBV2pSOWF3QUFBQUJKUlU1RXJrSmdnZz09Ij48IS0tIC0tPjxoMT5rPC9oMT48aW1nIGFsdD0iQTQiIGFyaWEtbGFiZWxsZWRieT0ibm9wZSIgd2lkdGg9MzAgaGVpZ2h0PTMwIHNyYz0iZGF0YTppbWFnZS9wbmc7YmFzZTY0LGlWQk9SdzBLR2dvQUFBQU5TVWhFVWdBQUFBRUFBQUFCQ0FZQUFBQWZGY1NKQUFBQURVbEVRVlI0Mm1OaytNOVFEd0FEaGdHQVdqUjlhd0FBQUFCSlJVNUVya0pnZ2c9PSI+PCEtLSAtLT48aDE+azwvaDE+PGltZyBhbHQ9IkE1IiByb2xlPW5vbmUgd2lkdGg9MzAgaGVpZ2h0PTMwIHNyYz0iZGF0YTppbWFnZS9wbmc7YmFzZTY0LGlWQk9SdzBLR2dvQUFBQU5TVWhFVWdBQUFBRUFBQUFCQ0FZQUFBQWZGY1NKQUFBQURVbEVRVlI0Mm1OaytNOVFEd0FEaGdHQVdqUjlhd0FBQUFCSlJVNUVya0pnZ2c9PSI+PCEtLSAtLT48aDE+azwvaDE+PGltZyBhbHQ9IkE2IiByb2xlPXByZXNlbnRhdGlvbiBhcmlhLWxhYmVsPUw2IHdpZHRoPTMwIGhlaWdodD0zMCBzcmM9ImRhdGE6aW1hZ2UvcG5nO2Jhc2U2NCxpVkJPUncwS0dnb0FBQUFOU1VoRVVnQUFBQUVBQUFBQkNBWUFBQUFmRmNTSkFBQUFEVWxFUVZSNDJtTmsrTTlRRHdBRGhnR0FXalI5YXdBQUFBQkpSVTVFcmtKZ2dnPT0iPjwhLS0gLS0+PGgxPms8L2gxPjxpbWcgYXJpYS1sYWJlbD0iIiBhbHQ9IkE3IiB3aWR0aD0zMCBoZWlnaHQ9MzAgc3JjPSJkYXRhOmltYWdlL3BuZztiYXNlNjQsaVZCT1J3MEtHZ29BQUFBTlNVaEVVZ0FBQUFFQUFBQUJDQVlBQUFBZkZjU0pBQUFBRFVsRVFWUjQybU5rK005UUR3QURoZ0dBV2pSOWF3QUFBQUJKUlU1RXJrSmdnZz09Ij48IS0tIC0tPjxoMT5rPC9oMT48aW1nIGFsdD0iIiBhcmlhLWxhYmVsPSJMOCIgd2lkdGg9MzAgaGVpZ2h0PTMwIHNyYz0iZGF0YTppbWFnZS9wbmc7YmFzZTY0LGlWQk9SdzBLR2dvQUFBQU5TVWhFVWdBQUFBRUFBQUFCQ0FZQUFBQWZGY1NKQUFBQURVbEVRVlI0Mm1OaytNOVFEd0FEaGdHQVdqUjlhd0FBQUFCSlJVNUVya0pnZ2c9PSI+PCEtLSAtLT48aDE+azwvaDE+PGltZyBhbHQ9IkE5IiByb2xlPWltZyB3aWR0aD0zMCBoZWlnaHQ9MzAgc3JjPSJkYXRhOmltYWdlL3BuZztiYXNlNjQsaVZCT1J3MEtHZ29BQUFBTlNVaEVVZ0FBQUFFQUFBQUJDQVlBQUFBZkZjU0pBQUFBRFVsRVFWUjQybU5rK005UUR3QURoZ0dBV2pSOWF3QUFBQUJKUlU1RXJrSmdnZz09Ij48IS0tIC0tPjxoMT5rPC9oMT48aW1nIGFsdD0iQTEwIiByb2xlPWJ1dHRvbiB3aWR0aD0zMCBoZWlnaHQ9MzAgc3JjPSJkYXRhOmltYWdlL3BuZztiYXNlNjQsaVZCT1J3MEtHZ29BQUFBTlNVaEVVZ0FBQUFFQUFBQUJDQVlBQUFBZkZjU0pBQUFBRFVsRVFWUjQybU5rK005UUR3QURoZ0dBV2pSOWF3QUFBQUJKUlU1RXJrSmdnZz09Ij48IS0tIC0tPjxoMT5rPC9oMT48aW1nIGFsdD0iQTExIiBhcmlhLWhpZGRlbj0iVFJVRSIgd2lkdGg9MzAgaGVpZ2h0PTMwIHNyYz0iZGF0YTppbWFnZS9wbmc7YmFzZTY0LGlWQk9SdzBLR2dvQUFBQU5TVWhFVWdBQUFBRUFBQUFCQ0FZQUFBQWZGY1NKQUFBQURVbEVRVlI0Mm1OaytNOVFEd0FEaGdHQVdqUjlhd0FBQUFCSlJVNUVya0pnZ2c9PSI+PCEtLSAtLT48aDE+azwvaDE+PGltZyByb2xlPXByZXNlbnRhdGlvbiB3aWR0aD0zMCBoZWlnaHQ9MzAgc3JjPSJkYXRhOmltYWdlL3BuZztiYXNlNjQsaVZCT1J3MEtHZ29BQUFBTlNVaEVVZ0FBQUFFQUFBQUJDQVlBQUFBZkZjU0pBQUFBRFVsRVFWUjQybU5rK005UUR3QURoZ0dBV2pSOWF3QUFBQUJKUlU1RXJrSmdnZz09Ij48IS0tIC0tPjxoMT5rPC9oMT48aW1nIGFsdD0iIiByb2xlPWltZyB3aWR0aD0zMCBoZWlnaHQ9MzAgc3JjPSJkYXRhOmltYWdlL3BuZztiYXNlNjQsaVZCT1J3MEtHZ29BQUFBTlNVaEVVZ0FBQUFFQUFBQUJDQVlBQUFBZkZjU0pBQUFBRFVsRVFWUjQybU5rK005UUR3QURoZ0dBV2pSOWF3QUFBQUJKUlU1RXJrSmdnZz09Ij48IS0tIC0tPjxoMT5rPC9oMT48aW1nIGFsdD0iQTEyIiByb2xlPSJib2d1cyBub25lIiB3aWR0aD0zMCBoZWlnaHQ9MzAgc3JjPSJkYXRhOmltYWdlL3BuZztiYXNlNjQsaVZCT1J3MEtHZ29BQUFBTlNVaEVVZ0FBQUFFQUFBQUJDQVlBQUFBZkZjU0pBQUFBRFVsRVFWUjQybU5rK005UUR3QURoZ0dBV2pSOWF3QUFBQUJKUlU1RXJrSmdnZz09Ij48IS0tIC0tPjxoMT5rPC9oMT48aW1nIGFsdD0iQTEzIiByb2xlPW5vbmUgdGFiaW5kZXg9MCB3aWR0aD0zMCBoZWlnaHQ9MzAgc3JjPSJkYXRhOmltYWdlL3BuZztiYXNlNjQsaVZCT1J3MEtHZ29BQUFBTlNVaEVVZ0FBQUFFQUFBQUJDQVlBQUFBZkZjU0pBQUFBRFVsRVFWUjQybU5rK005UUR3QURoZ0dBV2pSOWF3QUFBQUJKUlU1RXJrSmdnZz09Ij48IS0tIC0tPjxoMT5rPC9oMT48aW1nIGFsdD0iIiB0aXRsZT0iVDE0IiAgd2lkdGg9MzAgaGVpZ2h0PTMwIHNyYz0iZGF0YTppbWFnZS9wbmc7YmFzZTY0LGlWQk9SdzBLR2dvQUFBQU5TVWhFVWdBQUFBRUFBQUFCQ0FZQUFBQWZGY1NKQUFBQURVbEVRVlI0Mm1OaytNOVFEd0FEaGdHQVdqUjlhd0FBQUFCSlJVNUVya0pnZ2c9PSI+PCEtLSAtLT48aDI+aGlkZGVuIGFuYzwvaDI+PGRpdiBhcmlhLWhpZGRlbj10cnVlPjxpbWcgYWx0PSJIIiB3aWR0aD0zMCBoZWlnaHQ9MzAgc3JjPSJkYXRhOmltYWdlL3BuZztiYXNlNjQsaVZCT1J3MEtHZ29BQUFBTlNVaEVVZ0FBQUFFQUFBQUJDQVlBQUFBZkZjU0pBQUFBRFVsRVFWUjQybU5rK005UUR3QURoZ0dBV2pSOWF3QUFBQUJKUlU1RXJrSmdnZz09Ij5oaWR0ZXh0PC9kaXY+PGgyPm1pc3Npbmc8L2gyPjxpbWcgYWx0PSJtaXNzaW5nIG9uZSIgd2lkdGg9MTUwIGhlaWdodD00MCBzcmM9ImRhdGE6aW1hZ2UvcG5nO2Jhc2U2NCxBQUFBIj48aDI+bWlzc2luZyBub2FsdDwvaDI+PGltZyB3aWR0aD0xNTAgaGVpZ2h0PTQwIHNyYz0iZGF0YTppbWFnZS9wbmc7YmFzZTY0LEFBQUEiPjxoMj5taXNzaW5nIG5vc2l6ZTwvaDI+PGltZyBhbHQ9Im1pc3NpbmcgdGhyZWUiIHNyYz0iZGF0YTppbWFnZS9wbmc7YmFzZTY0LEFBQUEiPjxoMj5taXNzaW5nIGVtcHR5PC9oMj48aW1nIGFsdD0iIiB3aWR0aD00MCBoZWlnaHQ9NDAgc3JjPSJkYXRhOmltYWdlL3BuZztiYXNlNjQsQUFBQSI+PGgyPmRsPC9oMj48ZGw+PGR0PnQ8L2R0PjxkZD5kPC9kZD48L2RsPjxoMj5kbCBlbmQ8L2gyPjxkaXYgc3R5bGU9ImRpc3BsYXk6bGlzdC1pdGVtO21hcmdpbi1sZWZ0OjMwcHgiPmxpIGRpdjwvZGl2PjxoMj5zdW1tYXJ5PC9oMj48ZGV0YWlscyBvcGVuPjxzdW1tYXJ5PnN1bTwvc3VtbWFyeT54PC9kZXRhaWxzPjxoMj5ibG9jayBsaTwvaDI+PHVsPjxsaSBzdHlsZT0iZGlzcGxheTpibG9jayI+YmxrPC9saT48L3VsPjxoMj5pbnNpZGU8L2gyPjx1bCBzdHlsZT0ibGlzdC1zdHlsZS1wb3NpdGlvbjppbnNpZGUiPjxsaT5pbnM8L2xpPjwvdWw+PGgyPnJvbGVsaXN0PC9oMj48dWwgcm9sZT1wcmVzZW50YXRpb24+PGxpPnJwPC9saT48L3VsPjxkaXYgcm9sZT1saXN0PjxkaXYgcm9sZT1saXN0aXRlbT54PC9kaXY+PC9kaXY+PGgyPmN1c3RvbSBtYXJrZXI8L2gyPjxzdHlsZT4uYyBsaTo6bWFya2Vye2NvbnRlbnQ6IiMgIn08L3N0eWxlPjx1bCBjbGFzcz1jPjxsaT5jbTwvbGk+PC91bD48aDI+c2hhZG93PC9oMj48ZGl2IGlkPWg+PGxpPnNsb3R0ZWQ8L2xpPjwvZGl2PjxkaXYgaWQ9aDI+c2xvdHRlZCBsaW5rIHRleHQ8L2Rpdj48c2NyaXB0PmguYXR0YWNoU2hhZG93KHttb2RlOidvcGVuJ30pLmlubmVySFRNTD0nPHVsPjxzbG90Pjwvc2xvdD48bGk+b3duPC9saT48L3VsPic7aDIuYXR0YWNoU2hhZG93KHttb2RlOidvcGVuJ30pLmlubmVySFRNTD0nPGgzPjxhIGhyZWY9Imh0dHBzOi8vcy5leGFtcGxlLyI+PHNsb3Q+PC9zbG90PjwvYT48L2gzPic8L3NjcmlwdD48aDI+Ymc8L2gyPjxkaXYgc3R5bGU9ImNvbnRlbnQ6dXJsKGRhdGE6aW1hZ2UvcG5nO2Jhc2U2NCxpVkJPUncwS0dnb0FBQUFOU1VoRVVnQUFBQUVBQUFBQkNBWUFBQUFmRmNTSkFBQUFEVWxFUVZSNDJtTmsrTTlRRHdBRGhnR0FXalI5YXdBQUFBQkpSVTVFcmtKZ2dnPT0pO3dpZHRoOjIwcHgiPjwvZGl2Pjx1bCBzdHlsZT0ibGlzdC1zdHlsZS1pbWFnZTp1cmwoZGF0YTppbWFnZS9wbmc7YmFzZTY0LGlWQk9SdzBLR2dvQUFBQU5TVWhFVWdBQUFBRUFBQUFCQ0FZQUFBQWZGY1NKQUFBQURVbEVRVlI0Mm1OaytNOVFEd0FEaGdHQVdqUjlhd0FBQUFCSlJVNUVya0pnZ2c9PSkiPjxsaT5sc2k8L2xpPjwvdWw+PHAgY2xhc3M9cT5xPC9wPjxzdHlsZT4ucTo6YmVmb3Jle2NvbnRlbnQ6dXJsKGRhdGE6aW1hZ2UvcG5nO2Jhc2U2NCxpVkJPUncwS0dnb0FBQUFOU1VoRVVnQUFBQUVBQUFBQkNBWUFBQUFmRmNTSkFBQUFEVWxFUVZSNDJtTmsrTTlRRHdBRGhnR0FXalI5YXdBQUFBQkpSVTVFcmtKZ2dnPT0pfTwvc3R5bGU+PGgyPnN2ZzwvaDI+PHN2ZyByb2xlPWltZyBhcmlhLWxhYmVsPVMgd2lkdGg9MzAgaGVpZ2h0PTMwPjxyZWN0IHdpZHRoPTMwIGhlaWdodD0zMCAvPjwvc3ZnPjxoMj5jYW52YXM8L2gyPjxjYW52YXMgaWQ9YyBhcmlhLWxhYmVsPWN2IHdpZHRoPTMwIGhlaWdodD0zMD48L2NhbnZhcz48c2NyaXB0PmMuZ2V0Q29udGV4dCgiMmQiKS5maWxsUmVjdCgwLDAsMzAsMzApPC9zY3JpcHQ+PGgyPmVuZDwvaDI+' | base64 -d > ref2.html
echo 'aW1wb3J0IHN5cw0KZnJvbSBweXBkZiBpbXBvcnQgUGRmUmVhZGVyDQpmcm9tIHB5cGRmLmdlbmVyaWMgaW1wb3J0ICoNCnI9UGRmUmVhZGVyKHN5cy5hcmd2WzFdKTsgcm9vdD1yLnRyYWlsZXJbJy9Sb290J107IHN0PXJvb3RbJy9TdHJ1Y3RUcmVlUm9vdCddDQpwcmludCh7azpyb290W2tdIGZvciBrIGluIHJvb3QgaWYgayBpbignL01hcmtJbmZvJywnL0xhbmcnLCcvVmlld2VyUHJlZmVyZW5jZXMnKX0sICdSb2xlTWFwJyxzdC5nZXQoJy9Sb2xlTWFwJykpDQpwYWdlcz17cC5pbmRpcmVjdF9yZWZlcmVuY2UuaWRudW06aSBmb3IgaSxwIGluIGVudW1lcmF0ZShyLnBhZ2VzKX0NCmRlZiB3YWxrKG8sZCk6DQogICAgbz1vLmdldF9vYmplY3QoKSBpZiBoYXNhdHRyKG8sJ2dldF9vYmplY3QnKSBlbHNlIG8NCiAgICBpZiBpc2luc3RhbmNlKG8sKGludCxOdW1iZXJPYmplY3QpKTogcHJpbnQoJyAnKmQrJ01DSUQnLG8pOyByZXR1cm4NCiAgICB0PW8uZ2V0KCcvVHlwZScpDQogICAgaWYgdD09Jy9NQ1InOiBwcmludCgnICcqZCsnTUNSIHAlcyAjJXMnJShwYWdlc1tvLnJhd19nZXQoJy9QZycpLmlkbnVtXSBpZiAnL1BnJyBpbiBvIGVsc2UgJy0nLG9bJy9NQ0lEJ10pKTsgcmV0dXJuDQogICAgaWYgdD09Jy9PQkpSJzoNCiAgICAgICAgYT1vWycvT2JqJ107IHByaW50KCcgJypkKydPQkpSJyxwYWdlc1tvLnJhd19nZXQoJy9QZycpLmlkbnVtXSBpZiAnL1BnJyBpbiBvIGVsc2UgJy0nLGEuZ2V0KCcvU3VidHlwZScpLCdTUCcsYS5nZXQoJy9TdHJ1Y3RQYXJlbnQnKSxhLmdldCgnL0NvbnRlbnRzJyksYVsnL1JlY3QnXSk7IHJldHVybg0KICAgIHByaW50KCcgJypkK3N0cihvLmdldCgnL1MnKSkse2s6c3RyKHYpIGZvciBrLHYgaW4gby5pdGVtcygpIGlmIGsgbm90IGluKCcvUycsJy9LJywnL1AnLCcvVHlwZScsJy9QZycsJy9JRCcpfSkNCiAgICBrPW8uZ2V0KCcvSycsW10pOyBrPWsuZ2V0X29iamVjdCgpIGlmIGhhc2F0dHIoaywnZ2V0X29iamVjdCcpIGVsc2Ugaw0KICAgIGZvciB4IGluIChrIGlmIGlzaW5zdGFuY2UoayxsaXN0KSBlbHNlIFtrXSk6IHdhbGsoeCxkKzIpDQprPXN0WycvSyddDQpmb3IgeCBpbiAoayBpZiBpc2luc3RhbmNlKGssbGlzdCkgZWxzZSBba10pOiB3YWxrKHgsMCkNCmZvciBpLHAgaW4gZW51bWVyYXRlKHIucGFnZXMpOg0KICAgIHByaW50KCdwYWdlJyxpLCdTUCcscC5nZXQoJy9TdHJ1Y3RQYXJlbnRzJyksJ1RhYnMnLHAuZ2V0KCcvVGFicycpLCdhbm5vdHMnLFsoYS5nZXRfb2JqZWN0KCkuZ2V0KCcvU3RydWN0UGFyZW50Jyksc3RyKGEuZ2V0X29iamVjdCgpLmdldCgnL0EnKSBvciBhLmdldF9vYmplY3QoKS5nZXQoJy9EZXN0JykpKSBmb3IgYSBpbiBwLmdldCgnL0Fubm90cycsW10pXSkNCiAgICBpZiBsZW4oc3lzLmFyZ3YpPjI6DQogICAgICAgIGltcG9ydCByZTsgcHJpbnQocmUuZmluZGFsbChyYidbXlxuXSooPzpCREN8Qk1DKScscC5nZXRfY29udGVudHMoKS5nZXRfZGF0YSgpKSkNCg==' | base64 -d > dump.py
python3 -m http.server 8123 --bind 127.0.0.1 >/dev/null 2>&1 & S=$!
sleep 1
for f in ref ref2; do
  if timeout 60 "$B" pdf --tagged-pdf -o $f.pdf http://127.0.0.1:8123/$f.html > $f.log 2>&1; then echo "ok printed $f"; else echo "FAIL printed $f"; cat $f.log; rc=1; fi
  if qpdf --check $f.pdf > q.txt 2>&1; then echo "ok qpdf $f"; else echo "FAIL qpdf $f"; cat q.txt; rc=1; fi
  if PYTHONIOENCODING=utf8 python3 dump.py $f.pdf v > $f.txt 2>&1; then echo "ok read $f"; else echo "FAIL read $f"; rc=1; fi
  echo "TREE $f"; cat $f.txt
done
# --- review: a hard page, structure check, old and new program side by side ---
cat > hard.py <<'PY'
I="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg=="
S="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='40' height='40'%3E%3Cg opacity='.5'%3E%3Crect width='20' height='20'/%3E%3Ctext y='30'%3Ehi%3C/text%3E%3C/g%3E%3C/svg%3E"
img=lambda alt,st='',src=I,x='': f'<img alt="{alt}" {x} style="width:30px;height:30px;{st}" src="{src}">'
b=[f'<table><thead><tr><th>{img("head")}<a href="/h">hl</a><ul><li>hi</li></ul></th></tr></thead>'+''.join(f'<tr><td style="height:200px">r{i}</td></tr>' for i in range(12))+'</table>']
b.append(f'<div>{img("split","display:block;width:200px;height:2500px")}</div>')
b.append(f'<div>{img("splitsvg","display:block;width:200px;height:2500px",S)}</div>')
b.append('<ul><li>'+ 'long item <a href="/l">'+ 'word '*3000+'</a></li></ul>')
b.append(f'<a href="/big" style="display:block"><p>in</p>{img("inlink","height:1500px;width:50px")}<p>out</p></a>')
for st in ['opacity:.5','filter:blur(1px)','mix-blend-mode:multiply','isolation:isolate','clip-path:circle(10px)','border-radius:9px;overflow:hidden','transform:rotate(20deg)','transform:scale(0)','transform:perspective(100px) rotateY(30deg)','position:fixed;top:0','position:absolute','float:right','visibility:hidden;overflow:hidden','width:0','height:0','height:.3px','object-fit:cover','mask-image:linear-gradient(black,transparent)','display:block;overflow:hidden','padding:9px;border:2px solid;background:red']:
    b.append(f'<p>t{img("s:"+st.split(";")[0],st)}{img("v:"+st.split(";")[0],st,S)}u</p>')
b.append(f'<svg width=90 height=90><foreignObject width=90 height=90><ul><li>fo {img("fo")}</li></ul></foreignObject></svg>')
b.append('<ol style="columns:3">'+''.join(f'<li>c{i}<ul><li>n</li></ul></li>' for i in range(300))+'</ol>')
b.append('<ul dir=rtl><li>\u05d0\u05d1</li></ul><ul style="opacity:.4"><li>o <a href="/o">ol</a></li></ul><ul><li style="position:relative;z-index:-1">z</li><li style="display:flex"><b>f</b></li><li style="overflow:hidden">h</li></ul>')
b.append(f'{img("(paren) \\ &lt;x&gt; &amp; \u4f60\u597d \u202e&#0;")}{img("L"*40000)}{img("",x="role=img")}{img("\U0001f642"*9000)}')
open('hard.html','w',encoding='utf8').write('<!doctype html><meta charset=utf8><body>'+''.join(b))
open('many.html','w',encoding='utf8').write('<!doctype html><meta charset=utf8><body>'+''.join(f'<ul><li>item {i} <a href="/{i}">link</a> {img("p%d"%i)}</li></ul>' for i in range(4000)))
PY
python3 hard.py
cat > verify.py <<'PY'
import sys
from collections import Counter
from pypdf import PdfReader
from pypdf.generic import ContentStream
r=PdfReader(sys.argv[1]); st=r.trailer['/Root']['/StructTreeRoot']; bad=[]
nums=st['/ParentTree']['/Nums']; keys=[int(k) for k in nums[::2]]; tree={int(nums[i]):nums[i+1] for i in range(0,len(nums),2)}
if keys!=sorted(set(keys)) or keys and keys[-1]>=st['/ParentTreeNextKey']: bad.append('keys')
pg={p.indirect_reference.idnum:i for i,p in enumerate(r.pages)}; mcr={}; objr={}; els=[]
todo=[(x,st.indirect_reference.idnum) for x in st['/K']]
while todo:
    ref,up=todo.pop(); o=ref.get_object()
    if o.raw_get('/P').idnum!=up: bad.append(f'parent of {ref.idnum}')
    alt=o.get('/Alt'); rec=dict(s=o['/S'],alt=alt,m=[],o=0); els.append(rec)
    for k in o.get('/K',[]):
        d=k.get_object()
        if d.get('/Type')=='/MCR':
            q=(pg[d.raw_get('/Pg').idnum],int(d['/MCID'])); rec['m'].append(q)
            if q in mcr: bad.append(f'dup {q}')
            mcr[q]=ref.idnum
        elif d.get('/Type')=='/OBJR': objr[d.raw_get('/Obj').idnum]=ref.idnum; rec['o']+=1
        else: todo.append((k,ref.idnum))
seen=set()
for i,p in enumerate(r.pages):
    stack=[]; ids=[]
    for args,op in ContentStream(p.get_contents(),r).operations:
        if op in (b'q',b'BT'): stack.append(op)
        elif op==b'BDC':
            if b'BDC' in stack: bad.append(f'nested p{i}')
            stack.append(op); ids.append(int(args[1]['/MCID']))
        elif op in (b'Q',b'ET',b'EMC'):
            want={b'Q':b'q',b'ET':b'BT',b'EMC':b'BDC'}[op]
            if not stack or stack.pop()!=want: bad.append(f'nesting p{i} {op}'); break
    if stack: bad.append(f'open p{i} {stack[:3]}')
    if ids!=list(range(len(ids))): bad.append(f'ids p{i}')
    if ids:
        arr=tree.get(int(p['/StructParents'])); seen.add(int(p['/StructParents']))
        if arr is None or [a.idnum for a in arr]!=[mcr.get((i,m)) for m in ids]: bad.append(f'parent tree p{i}')
    elif '/StructParents' in p: bad.append(f'key without content p{i}')
    for a in p.get('/Annots',[]):
        o=a.get_object()
        if '/StructParent' in o:
            k=int(o['/StructParent']); seen.add(k)
            if nums[keys.index(k)*2+1].idnum!=objr.get(a.idnum): bad.append(f'annot {a.idnum}')
if seen!=set(keys): bad.append('unused keys')
print('pages',len(r.pages),'roles',dict(Counter(e['s'] for e in els)),'marks',len(mcr),'objr',len(objr))
if len(sys.argv)>2:
    for e in els:
        if e['s']=='/Figure': print('fig',ascii((e['alt'] or '-')[:40]),len(e['alt'] or ''),'pages',[m[0] for m in e['m']])
print('FAIL structure '+str(bad[:10]) if bad else 'ok structure '+sys.argv[1]); sys.exit(bool(bad))
PY
cp "$B" /tmp/new-bb
cd "$REPO" # BASE comes from the workflow: the fork's own main is older
npm ci --prefix tests/cdp --ignore-scripts --no-audit --no-fund >/dev/null 2>&1 || { echo "FAIL npm ci"; rc=1; }
if node tests/cdp/run.mjs --browser /tmp/new-bb --filter pdf --jobs 3 > /tmp/c.txt 2>&1; then echo "ok cdp pdf cases"; else echo "FAIL cdp pdf cases"; rc=1; fi
sed 's/^/new: /' /tmp/c.txt | tail -12
git checkout -q "$BASE" -- pkg && git rm -qf pkg/print/tags_tests.blood && ./install.sh build > /tmp/b.txt 2>&1 || { echo "FAIL building main"; tail -25 /tmp/b.txt; rc=1; }
cp "$B" /tmp/old-bb; cmp -s /tmp/old-bb /tmp/new-bb && { echo "FAIL both programs are the same"; rc=1; }
if node tests/cdp/run.mjs --browser /tmp/old-bb --filter "pdf structure describes" --jobs 3 > /tmp/c.txt 2>&1; then echo "FAIL the new case passes on main"; rc=1; else echo "ok the new case fails on main"; fi
sed -e 's/^/old: /' -e 's/FAIL/fails/' /tmp/c.txt | tail -5
cd /tmp/x
for f in hard many; do
  for v in old new; do for m in plain tagged shot; do
    a="pdf --print-background"; e=pdf; [ $m = tagged ] && a="pdf --print-background --tagged-pdf"; [ $m = shot ] && { a="screenshot --full-page"; e=png; }
    /usr/bin/time -f "$f $v $m %es %MKB" timeout 120 /tmp/$v-bb $a -o $f-$v-$m.$e http://127.0.0.1:8123/$f.html 2> t.txt || { echo "FAIL run $f $v $m"; cat t.txt; rc=1; }; tail -1 t.txt
  done; done
  for m in plain.pdf shot.png; do if cmp $f-old-$m $f-new-$m; then echo "ok same bytes $f $m"; else echo "FAIL bytes differ $f $m"; rc=1; fi; done
  qpdf --check $f-new-tagged.pdf >/dev/null && echo "ok qpdf $f" || { echo "FAIL qpdf $f"; rc=1; }
  python3 verify.py $f-new-tagged.pdf $([ $f = hard ] && echo v) || rc=1
done
kill $S
exit $rc
