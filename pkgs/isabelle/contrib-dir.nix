# Contrib directory of Isabelle (relative to a store path). On Darwin, the
# distribution is an app bundle whose top-level contrib is a symlink into
# Contents/Resources, which symlinkJoin in withComponents cannot merge into.
{ stdenv, isabelle }:

"share/${isabelle.dirname}${if stdenv.hostPlatform.isDarwin then "/Contents/Resources" else ""}/contrib"
