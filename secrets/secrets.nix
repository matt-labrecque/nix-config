# agenix recipients. Not imported by the flake; read by the `agenix` CLI.
# Add a secret:  cd secrets && agenix -e <name>.age
# Then declare it with `age.secrets.<name>.file = ../secrets/<name>.age;`.
# Home Manager decrypts with ~/.ssh/id_ed25519 (modules/home-manager/git.nix).

# TODO: Write secrets for github, etc.
let
  mlabrecque = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIeEZKXAJ0We9NYwQmC4fENGXcwio4B++M7iWWwkn2qD mheenan@Matts-MacBook-Air.local";
  users = [ mlabrecque ];
in
{
  "github-email.age".publicKeys = [ mlabrecque ];
}
