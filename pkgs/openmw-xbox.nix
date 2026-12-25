{ openmw, fetchFromGitLab }:

openmw.overrideAttrs (old: {
  pname = "openmw-xbox";
  version = "0.53.0-xbox";

  src = fetchFromGitLab {
    owner = "ilikegothmommys";
    repo = "openmw-xbox";
    rev = "18586a0d98e356342cb90b3a8bdae21188bb6fed"; # XBOX-UI-Master branch
    hash = "sha256-jmuyfbVuXZdrzaBWsxFRqVwFJzAXewJCHbT5fibxhXg=";
  };

  # the original reads src.tag, which is null when you use rev
  meta = old.meta // { changelog = null; };
})
