# Runs "packetlens --read <INPUT>" and checks the exit code, stdout and stderr.
#
# Required: PROGRAM, INPUT, EXPECTED_EXIT, EXPECTED_STDERR (a regular expression)
# Optional: EXPECTED_STDOUT_FILE. Without it, stdout must be empty.

foreach(name PROGRAM INPUT EXPECTED_EXIT EXPECTED_STDERR)
    if(NOT DEFINED ${name})
        message(FATAL_ERROR "${name} is not set")
    endif()
endforeach()

execute_process(
    COMMAND "${PROGRAM}" --read "${INPUT}"
    RESULT_VARIABLE exit_code
    OUTPUT_VARIABLE stdout
    ERROR_VARIABLE stderr
)

set(expected_stdout "")
if(DEFINED EXPECTED_STDOUT_FILE)
    file(READ "${EXPECTED_STDOUT_FILE}" expected_stdout)
    # Git may check the file out with CRLF line endings.
    string(REPLACE "\r\n" "\n" expected_stdout "${expected_stdout}")
endif()

# Report every mismatch before failing.
set(failed FALSE)
if(NOT "${exit_code}" STREQUAL "${EXPECTED_EXIT}")
    message(SEND_ERROR "exit code: expected ${EXPECTED_EXIT}, got ${exit_code}")
    set(failed TRUE)
endif()
if(NOT "${stdout}" STREQUAL "${expected_stdout}")
    message(SEND_ERROR "stdout: expected\n[${expected_stdout}]\ngot\n[${stdout}]")
    set(failed TRUE)
endif()
if(NOT "${stderr}" MATCHES "${EXPECTED_STDERR}")
    message(SEND_ERROR "stderr: expected a match for ${EXPECTED_STDERR}, got\n[${stderr}]")
    set(failed TRUE)
endif()
if(failed)
    message(FATAL_ERROR "CLI check failed")
endif()
