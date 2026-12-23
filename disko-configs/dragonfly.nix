# {
#   disko.devices = {
#     disk = {
#       main = {
#         type = "disk";
#         device = "/dev/vdb";
#         content = {
#           type = "gpt";
#           partitions = {
#             ESP = {
#               size = "512M";
#               type = "EF00";
#               content = {
#                 type = "filesystem";
#                 format = "vfat";
#                 mountpoint = "/boot";
#                 mountOptions = [ "umask=0077" ];
#               };
#             };
#             luks = {
#               size = "100%";
#               content = {
#                 type = "luks";
#                 name = "crypted";
#                 # disable settings.keyFile if you want to use interactive password entry
#                 #passwordFile = "/tmp/secret.key"; # Interactive
#                 settings = {
#                   allowDiscards = true;
#                   keyFile = "/tmp/secret.key";
#                 };
#                 additionalKeyFiles = [ "/tmp/additionalSecret.key" ];
#                 content = {
#                   type = "btrfs";
#                   extraArgs = [ "-f" ];
#                   subvolumes = {
#                     "/root" = {
#                       mountpoint = "/";
#                       mountOptions = [
#                         "compress=zstd"
#                         "noatime"
#                       ];
#                     };
#                     "/home" = {
#                       mountpoint = "/home";
#                       mountOptions = [
#                         "compress=zstd"
#                         "noatime"
#                       ];
#                     };
#                     "/nix" = {
#                       mountpoint = "/nix";
#                       mountOptions = [
#                         "compress=zstd"
#                         "noatime"
#                       ];
#                     };
#                     "/swap" = {
#                       mountpoint = "/.swapvol";
#                       swap.swapfile.size = "20M";
#                     };
#                   };
#                 };
#               };
#             };
#           };
#         };
#       };
#     };
#   };
# }
{
  fileSystems."/nix".neededForBoot = true;
  fileSystems."/persistent".neededForBoot = true; # sometimes needed too

  disko.devices.nodev = {
    "/" = {
      fsType = "tmpfs";
      mountOptions = [
        "size=25%"
        "mode=755"
      ];
    };
  };

  disko.devices.disk.main = {
    device = "/dev/sda";
    type = "disk";

    content.type = "gpt";

    content.partitions.boot = {
      name = "boot";
      size = "1M";
      type = "EF02";
    };

    content.partitions.esp = {
      name = "ESP";
      size = "1G";
      type = "EF00";

      content = {
        type = "filesystem";
        format = "vfat";
        mountpoint = "/boot";
      };
    };

    content.partitions.swap = {
      size = "4G";

      content = {
        type = "swap";
        resumeDevice = true;
      };
    };

    content.partitions.root = {
      name = "root";
      size = "100%";

      content = {
        type = "btrfs";
        extraArgs = ["-f"];

        subvolumes = {
          "/persistent" = {
            mountOptions = ["subvol=persistent" "noatime"];
            mountponits = "/persistent";
          }:

          "/persistent" = {
            mountOptions = ["subvol=nix" "noatime"];
            mountponits = "/nix";
          }:
        };
      };
    };
  };
}
