# homeassistant.nix: mount Home Assistant's config folder at /mnt/homeassistant
{  pkgs, ... }:

{

  system.fsPackages = [ pkgs.sshfs ];

  fileSystems."/mnt/homeassistant" = {
    device = "root@homeassistant.local:/homeassistant";
    fsType = "sshfs";
    noCheck = true;
    options = [
      "noauto"
      "nofail"
      "_netdev"
      "x-systemd.automount"
      "x-systemd.mount-timeout=15s"

      "allow_other"
      "default_permissions"
      "uid=1000"
      "gid=100"

      "reconnect"
      "ServerAliveInterval=15"
      "ServerAliveCountMax=3"
      "IdentityFile=/home/dan/.ssh/id_ed25519"
      "UserKnownHostsFile=/home/dan/.ssh/known_hosts"
    ];
  };
}
