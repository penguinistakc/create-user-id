#!/bin/zsh
# Alfred Script Filter: generate a random ID, optionally prefixed with the query.
#
#   uid          -> k3j9x0m2qp7w
#   uid cust     -> cust--k3j9x0m2qp7w

setopt extendedglob

# Crockford-style base32, lowercase: no i, l, o, u to avoid ambiguity.
alphabet='0123456789abcdefghjkmnpqrstvwxyz'
length=12
separator='--'

# Read from the kernel CSPRNG; tr -dc discards bytes outside the alphabet,
# so every character is equally likely.
rid=$(LC_ALL=C tr -dc "$alphabet" </dev/urandom | head -c $length)

# Trim surrounding whitespace, drop control characters, turn underscores into
# dashes, and strip trailing dashes (so "my_" gives "my--<id>", not "my---<id>").
prefix=${1-}
prefix=${prefix##[[:space:]]#}
prefix=${prefix%%[[:space:]]#}
prefix=${prefix//[[:cntrl:]]/}
prefix=${prefix//_/-}
prefix=${prefix%%-#}

if [[ -n $prefix ]]; then
  value="${prefix}${separator}${rid}"
else
  value=$rid
fi

# Escape for JSON (backslash first, then double quote).
json=${value//\\/\\\\}
json=${json//\"/\\\"}

print -r -- "{\"items\":[{\"title\":\"$json\",\"subtitle\":\"Press Enter to copy to clipboard\",\"arg\":\"$json\",\"text\":{\"copy\":\"$json\",\"largetype\":\"$json\"}}]}"
