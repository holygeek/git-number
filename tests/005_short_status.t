#!/bin/bash

source "$(dirname "$0")/lib/test-lib.sh"

plan 5

setup

# Test: Show status in short format
(
    cd "$workdir"
    echo 'one' > one.txt
    git init -q
    git add .
)
got=$(cd "$workdir" && git number --color=never -s)
assert_eq "$got" "1 A  one.txt" "Show status in short format"

# Test: git number list: Handle short status
got=$(cd "$workdir" && git number list 1)
assert_eq "$got" "one.txt" "git number list: Handle short status"

# Widen the number column once the last entry has two digits.
(
    cd "$workdir"
    touch file{1..9}
    git add .
)
got=$(cd "$workdir" && git number --color=never -s)
assert_eq "$(echo "$got" | head -n 1)" " 1 A  file1" "Pad single-digit numbers on the left"
assert_eq "$(echo "$got" | tail -n 1)" "10 A  one.txt" "Align two-digit numbers"

got=$(cd "$workdir" && git number list 1)
assert_eq "$got" "file1" "Padding does not change cached IDs"

test_done
