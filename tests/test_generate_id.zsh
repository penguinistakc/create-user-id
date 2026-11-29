#!/bin/zsh
# Run: ./tests/test_generate_id.zsh
script=${0:A:h:h}/workflow/generate_id.zsh
id_re='[0-9abcdefghjkmnpqrstvwxyz]{12}'
pass=0 fail=0

# Run the Script Filter with the given args and extract items[0].arg via plutil,
# which also proves the output is valid JSON.
arg_for() { /bin/zsh $script "$@" | plutil -extract items.0.arg raw -o - - }

check() {  # check <name> <regex> <actual>
  if [[ $3 =~ $2 ]]; then (( pass++ )); print "ok   $1"
  else (( fail++ )); print "FAIL $1: got '$3'"; fi
}

check "no argument"            "^${id_re}\$"        "$(arg_for)"
check "empty argument"         "^${id_re}\$"        "$(arg_for '')"
check "whitespace-only prefix" "^${id_re}\$"        "$(arg_for '   ')"
check "prefix is trimmed"      "^cust--${id_re}\$"   "$(arg_for ' cust ')"
check "quotes and backslashes" "^a\"b\\\\c--${id_re}\$" "$(arg_for 'a"b\c')"
check "control chars dropped"  "^ab--${id_re}\$"     "$(arg_for $'a\tb')"
check "unicode prefix"         "^café--${id_re}\$"   "$(arg_for 'café')"
check "underscores become dashes" "^my-app-x--${id_re}\$"  "$(arg_for 'my_app_x')"
check "underscore-only prefix"  "^${id_re}\$"           "$(arg_for '_')"
check "trailing underscore"     "^my--${id_re}\$"       "$(arg_for 'my_')"
check "trailing dashes"         "^my--${id_re}\$"       "$(arg_for 'my--')"
check "inner dashes kept"       "^a--b--${id_re}\$"     "$(arg_for 'a--b-')"

a=$(arg_for) b=$(arg_for)
[[ $a != $b ]] && { (( pass++ )); print "ok   ids differ"; } || { (( fail++ )); print "FAIL ids differ"; }

print "\n$pass passed, $fail failed"
(( fail == 0 ))
