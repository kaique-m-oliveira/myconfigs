#!/bin/bash

mutool clean -gggg "$1" "$(basename "$1" .pdf)_pages_${2}_to_${3}.pdf" ${2}-${3}
