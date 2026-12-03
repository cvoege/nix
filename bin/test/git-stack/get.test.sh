# get.test.sh — `git stack get` / `git stack getf`

# Push someone else's commit to origin/<branch> from a second clone.
remote_commit() { # branch
  [[ -d "$SANDBOX/other" ]] || git clone --quiet "$SANDBOX/origin.git" "$SANDBOX/other" 2>/dev/null
  ( cd "$SANDBOX/other" && git fetch --quiet origin && git checkout --quiet -B "$1" "origin/$1" \
      && commit "remote work on $1" && git push --quiet origin "$1" )
}

remote_sha() { git ls-remote origin "refs/heads/$1" | cut -f1; }

test_get_fast_forwards_whole_stack() {
  make_repo
  linear_stack a b c
  git push --quiet -u origin a b c
  remote_commit a
  remote_commit c
  git checkout --quiet b
  run git stack get
  assert_success
  assert_eq "$(git rev-parse a)" "$(remote_sha a)" "a fast-forwarded"
  assert_eq "$(git rev-parse c)" "$(remote_sha c)" "c fast-forwarded"
  assert_synced b
  assert_head b
  assert_stderr_contains "a: fast-forwarded to origin/a"
  assert_stderr_contains "b: up to date"
}

test_get_fast_forwards_checked_out_branch() {
  make_repo
  linear_stack a b
  git push --quiet -u origin a b
  remote_commit b
  run git stack get
  assert_success
  assert_eq "$(git rev-parse HEAD)" "$(remote_sha b)" "HEAD fast-forwarded"
  [[ -z "$(git status --porcelain)" ]] || _fail "working tree should be clean"
}

test_get_leaves_local_ahead_and_unpushed_alone() {
  make_repo
  linear_stack a b
  git push --quiet -u origin a
  git checkout --quiet a
  commit "local only"
  local before; before=$(git rev-parse a)
  run git stack get
  assert_success
  assert_eq "$(git rev-parse a)" "$before" "local-ahead a untouched"
  assert_stderr_contains "a: ahead of origin/a"
  assert_stderr_contains "b: not on origin"
}

test_get_skips_diverged_and_fails() {
  make_repo
  linear_stack a b
  git push --quiet -u origin a b
  remote_commit a
  remote_commit b
  git checkout --quiet a
  git commit --quiet --amend -m "rewritten a"
  local before; before=$(git rev-parse a)
  git checkout --quiet b
  run git stack get
  assert_failure
  assert_eq "$(git rev-parse a)" "$before" "diverged a untouched"
  assert_eq "$(git rev-parse b)" "$(remote_sha b)" "b still fast-forwarded"
  assert_stderr_contains "diverged from origin, left as is: a"
  assert_stderr_contains "git stack getf"
}

test_get_skips_other_stacks() {
  make_repo
  linear_stack x
  git push --quiet -u origin x
  remote_commit x
  local before; before=$(git rev-parse x)
  git checkout --quiet main
  linear_stack a
  git push --quiet -u origin a
  run git stack get
  assert_success
  assert_eq "$(git rev-parse x)" "$before" "x is in another stack; untouched"
}

test_getf_resets_diverged_and_discards_changes() {
  make_repo
  linear_stack a b
  git push --quiet -u origin a b
  remote_commit a
  git checkout --quiet a
  git commit --quiet --amend -m "rewritten a"
  git checkout --quiet b
  commit "local b"
  echo dirty >>b.txt
  run git stack getf
  assert_success
  assert_synced a
  assert_synced b
  assert_head b
  [[ -z "$(git status --porcelain)" ]] || _fail "uncommitted changes should be discarded"
  assert_stderr_contains "b: reset to origin/b (dropped 1 local commit(s))"
}

test_getf_leaves_unpushed_alone() {
  make_repo
  linear_stack a b
  git push --quiet -u origin a
  local before; before=$(git rev-parse b)
  run git stack getf
  assert_success
  assert_eq "$(git rev-parse b)" "$before" "unpushed b untouched"
  assert_stderr_contains "b: not on origin"
}

test_getf_refuses_branch_in_other_worktree() {
  make_repo
  linear_stack a b
  git push --quiet -u origin a b
  remote_commit a
  local before; before=$(git rev-parse a)
  git worktree add --quiet "$SANDBOX/wt" a
  run git stack getf
  assert_failure
  assert_stderr_contains "other worktrees"
  assert_eq "$(git rev-parse a)" "$before" "a untouched"
}

test_get_on_trunk_fails() {
  make_repo
  run git stack get
  assert_failure
  assert_stderr_contains "on trunk"
}
