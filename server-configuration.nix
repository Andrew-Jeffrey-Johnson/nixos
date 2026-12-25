# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).
{
  config,
  system,
  inputs,
  pkgs,
  ...
}:
let
  domain = "luminlapid.com";
  publicIP = "174.174.78.80";
in
{
  luminlapid = {
    internationalization.enable = true;
    nixStoreSettings.enable = true;
  };

  fileSystems."/mnt/samsung1TSSD" = {
    device = "/dev/disk/by-uuid/e4e31c74-8443-4890-8f13-e69286da5762";
    fsType = "ext4";
  };
  fileSystems."/mnt/seagate1THDD" = {
    device = "/dev/disk/by-uuid/ecc2f68a-c709-46c4-acea-9dfab1d1705d";
    fsType = "ext4";
  };
  fileSystems."/mnt/seagate8THDD" = {
    device = "/dev/disk/by-uuid/afcc43f3-4abd-4b8d-b1ee-c5ff5bf020b4";
    fsType = "ext4";
  };

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Secret for WireGuard
  age.secrets.wireguard-private-key = {
    file = ./secrets/wireguard-private-key.age;
    owner = "nixos";
    group = "users";
  };
  services.samba = {
    enable = true;
    openFirewall = true;
    settings = {
      global = {
        "workgroup" = "WORKGROUP";
        "server string" = "smbnix";
        "netbios name" = "smbnix";
        "security" = "user";
        #"use sendfile" = "yes";
        #"max protocol" = "smb2";
        # note: localhost is the ipv6 localhost ::1
        "hosts allow" = "10.0.0.0/8";
        "hosts deny" = "ALL";
        "guest account" = "nobody";
        "map to guest" = "bad user";
      };
      "private" = {
        "path" = "/mnt/Shares/Private";
        "browseable" = "yes";
        "read only" = "no";
        "guest ok" = "no";
        "create mask" = "0655";
        "directory mask" = "0755";
        "force user" = "nixos";
        "force group" = "users";
        "vfs objects" = "streams_xattr";
      };
      "jellyfin-samsung1TSSD" = {
        "path" = "/mnt/samsung1TSSD/jellyfin";
        "browseable" = "yes";
        "available" = "yes";
        "read only" = "no";
        "guest ok" = "no";
        "create mask" = "0665";
        "directory mask" = "0775";
        "force user" = "nixos";
        "force group" = "jellyfin";
        "vfs objects" = "streams_xattr";
      };
      "jellyfin-seagate1THDD" = {
        "path" = "/mnt/seagate1THDD/jellyfin";
        "browseable" = "yes";
        "available" = "yes";
        "read only" = "no";
        "guest ok" = "no";
        "create mask" = "0665";
        "directory mask" = "0775";
        "force user" = "nixos";
        "force group" = "jellyfin";
        "vfs objects" = "streams_xattr";
      };
      "jellyfin-seagate8THDD" = {
        "path" = "/mnt/seagate8THDD/jellyfin";
        "browseable" = "yes";
        "available" = "yes";
        "read only" = "no";
        "guest ok" = "no";
        "create mask" = "0665";
        "directory mask" = "0775";
        "force user" = "nixos";
        "force group" = "jellyfin";
        "vfs objects" = "streams_xattr";
      };
    };
  };
  services.samba-wsdd = {
    enable = true;
    openFirewall = true;
  };
  services.jellyfin = {
    enable = true;
    openFirewall = true;
    user = "jellyfin";
  };

  networking = {
    hosts = {
      #"192.168.100.19" = [ "nextcloud" ];
      #"127.0.0.164" = [ "onlyoffice" ];
    };
    nat = {
      enable = true;
      # Use "ve-*" when using nftables instead of iptables
      internalInterfaces = [ "ve-+" ];
      #externalInterface = "ens3";
      externalInterface = "br0";
      # Lazy IPv6 connectivity for the container
      enableIPv6 = true;
    };
    firewall = {
      enable = true;
      allowPing = true;
      # for NFSv3; view with rpcinfo -p
      allowedTCPPorts = [
        51820 # WireGuard
        80
        443
        25565
        8090 # Yacy
      ];
      allowedUDPPorts = [
        51820 # WireGuard
        80
        443
        25565
        8090 # Yacy
      ];
    };
    # WireGuard VPN
    wireguard.interfaces = {
      wg0 = {
        # I followed this guide: https://thehightechsociety.com/how-to-use-wireguard/
        # Determines the IP address and subnet of the server's end of the tunnel interface.
        #ips = [ "10.0.0.183/24" ];

        # The port that WireGuard listens to. Must be accessible by the client.
        listenPort = 51820;

        # This allows the wireguard server to route your traffic to the internet and hence be like a VPN
        # For this to work you have to set the dnsserver IP of your router (or dnsserver of choice) in your clients
        postSetup = ''
          ${pkgs.iptables}/bin/iptables -t nat -A POSTROUTING -s ${publicIP}/24 -o eth0 -j MASQUERADE
        '';

        # This undoes the above command
        postShutdown = ''
          ${pkgs.iptables}/bin/iptables -t nat -D POSTROUTING -s ${publicIP}/24 -o eth0 -j MASQUERADE
        '';

        # Path to the private key file.
        #
        # Note: The private key can also be included inline via the privateKey option,
        # but this makes the private key world-readable; thus, using privateKeyFile is
        # recommended.
        privateKeyFile = config.age.secrets.wireguard-private-key.path;

        peers = [
          # List of allowed peers.
          #{ # Feel free to give a meaningful name
          # Public key of the peer (not a file path).
          #  publicKey = "{client public key}";
          # List of IPs assigned to this peer within the tunnel subnet. Used to configure routing.
          #  allowedIPs = [ "10.100.0.2/32" ];
          #}
          {
            # Andrew's Phone
            publicKey = "8Uuwm470YptkTrUOo4eujEaxlfDPhPFwJ5fn98ijBHE=";
            allowedIPs = [ "10.0.0.68/32" ];
          }
          {
            # Andrew's Dell Laptop
            publicKey = "vHqxk9NR0isoz6auBHmsm8Rt4neSaxzXbjN0g6Ny0kY=";
            allowedIPs = [ "10.0.0.22/32" ];
          }
          {
            # Ave's Phone
            publicKey = "jWRnrWupWyWUQMJCvvQHeXMQCDgRNl2ZrCIXJnImCUg=";
            allowedIPs = [ "10.0.0.102/32" ];
          }
          {
            # Mom's Phone
            publicKey = "FKfa8mhnQF/ar50jC4tliFyPWM1zb7FW6V7ia6mSQDk=";
            allowedIPs = [ "10.0.0.103/32" ];
          }
          #{
          #  # Mom's Desktop
          #  publicKey = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa=";
          #  allowedIPs = [ "10.0.0.104/32" ];
          #}
        ];
      };
    };
    bridges.br0.interfaces = [
      "eno3"
    ]; # Adjust interface accordingly

    ## Get bridge-ip with DHCP
    useDHCP = false;
    interfaces."br0".useDHCP = true;

    ## Set bridge-ip static
    interfaces."br0".ipv4.addresses = [
      {
        address = "10.0.0.183";
        prefixLength = 24;
      }
    ];
    defaultGateway = "10.0.0.1";
    nameservers = [
      "9.9.9.9"
      "10.0.0.1"
    ];
    #networkmanager.unmanaged = [ "interface-name:ve-*" ];
  };

  # Define a user account.
  users.users = {
    nixos = {
      isNormalUser = true;
      description = "Generic work account";
      extraGroups = [
        "networkmanager"
        "wheel"
        "jellyfin"
      ];
    };
    nextcloud = {
      uid = 991;
      isNormalUser = false;
      isSystemUser = true;
      group = "nextcloud";
    };
    nginx.extraGroups = [ "acme" ];
  };
  users.groups = {
    nextcloud = {
      gid = 989;
    };
  };

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment = {
    variables = {
      EDITOR = "nvim";
      SYSTEMD_EDITOR = "nvim";
      VISUAL = "nvim";
    };
    systemPackages = [
      pkgs.neovim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
      pkgs.git
      inputs.agenix.packages.${system}.default
      pkgs.adcli
      pkgs.realmd
      pkgs.samba
      pkgs.jellyfin
      pkgs.jellyfin-web
      pkgs.jellyfin-ffmpeg
      (pkgs.writeShellScriptBin "update" ''
        pushd /home/nixos/nixos
        echo "Pulling the latest changes from the git repository."
        if git fetch && git pull ;
        then
          echo "We have the latest changes. Run the command to build a new configuration."
          sudo nixos-rebuild switch --flake /home/nixos/nixos/#server
        fi
        popd
      '')
      pkgs.kitty
      pkgs.inetutils
      pkgs.jdk25_headless
    ];
  };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  programs.mtr.enable = true;
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };

  #------------------------------------------------------------------------------
  # calibre through luminlapid.com
  containers.calibre = {
    autoStart = true;
    privateNetwork = true;
    hostAddress = "192.168.100.14";
    localAddress = "192.168.100.15"; # Go to http://192.168.100.15 to view the website

    bindMounts = {
      #/path/in/container
      "/var/lib/calibre-server" = {
        hostPath = "/var/lib/calibre-server"; # /path/on/host
        isReadOnly = false;
      };
      #You can add more bindMounts here
    };

    config =
      {
        config,
        lib,
        ...
      }:
      {
        environment.systemPackages = [
          # Only add packages here if they cannot be added to user.blogger.packages
          # due to policy of least permissions
        ];

        users.users.calibre-server = {
          isNormalUser = false; # Don't set group to users or create home
          description = "User that the calibre server runs under";
        };

        services.calibre-server = {
          enable = true;
          port = 8383;
          host = "0.0.0.0";
          user = "calibre-server";
          libraries = [
            "/var/lib/calibre-server/calibrelibrary"
          ];
          auth = {
            enable = true;
            mode = "basic";
            userDb = "/var/lib/calibre-server/users.sqlite";
          };
          openFirewall = true;
        };

        #networking = {
        #  firewall.allowedTCPPorts = [ 8383 ];
        #  useHostResolvConf = lib.mkForce false;
        #};
        #services.resolved.enable = true;
        system.stateVersion = "25.05";
      };
  };
  #------------------------------------------------------------------------------

  # Calendar and contacts server
  # https://radicale.org/v3.html#simple-5-minute-setup
  services.radicale = {
    enable = true;
    settings = {
      server = {
        hosts = [ "127.0.0.4:5232" ];
      };
      storage = {
        filesystem_folder = "/var/lib/radicale/collections";
      };
      auth = {
        type = "htpasswd";
        htpasswd_filename = "/etc/radicale/radicale-users";
        htpasswd_encryption = "plain";
      };
    };
  };

  # Generic webdav server
  services.webdav = {
    enable = true;
    environmentFile = "/webdav/webdav.env";
    group = "webdav";
    settings = {
      address = "127.0.0.4";
      port = 7854;
      # This directory is considered root.
      # When a URL gets passed by proxy to this webdav service,
      # the resulting path will be /webdav/<PASSED URL>.
      directory = "/webdav";
      permissions = "CRUD";
      users = [
        {
          username = "{env}ENV_USERNAME";
          password = "{env}ENV_PASSWORD";
        }
      ];
    };
  };

  #------------------------------------------------------------------------------
  # onlyoffice through luminlapid.com
  containers.nextcloud = {
    autoStart = true;
    privateNetwork = true;
    #hostAddress = "192.168.100.18";
    hostBridge = "br0";
    localAddress = "10.0.0.179/24"; # Go to http://192.168.100.19 to view the website
    #forwardPorts = {
    #containerPort = 80;
    #hostPort = 7766;
    #};

    bindMounts = {
      "/nextcloud" = {
        hostPath = "/nextcloud";
        isReadOnly = false;
      };
      #You can add more bindMounts here
    };

    config =
      {
        config,
        lib,
        ...
      }:
      {
        environment.systemPackages = [
          # Only add packages here if they cannot be added to user.blogger.packages
          # due to policy of least permissions
          pkgs.ffmpeg
        ];

        # Nextcloud
        #environment.etc."nextcloud-admin-pass".text = "PWD";
        services.nextcloud = {
          enable = true;
          package = pkgs.nextcloud35;
          hostName = "cloud.${domain}";
          https = true;
          home = "/nextcloud";
          datadir = "/var/lib/nextcloud";
          configureRedis = true;
          #config.adminpassFile = "/etc/nextcloud-admin-pass";
          config.dbtype = "sqlite";
          phpOptions = {
            "opcache.interned_strings_buffer" = "32";
            "preview_max_filesize_image" = "-1";
            "preview_max_memory" = "-1";
          };
          maxUploadSize = "999G";
          settings = {
            # Some sane defaults required to satisfy Nextcloud configuration check
            maintenance_window_start = 1;
            default_phone_region = "US";
            log_type = "file";
            loglevel = 2; # User logins, file activites, warnings, errors, fatal errors.
            serverid = 0;
            enabledPreviewProviders = [
              "OC\\Preview\\PNG"
              "OC\\Preview\\JPEG"
              "OC\\Preview\\GIF"
              "OC\\Preview\\BMP"
              "OC\\Preview\\XBitmap"
              "OC\\Preview\\Krita"
              "OC\\Preview\\WebP"
              "OC\\Preview\\MarkDown"
              "OC\\Preview\\TXT"
              "OC\\Preview\\OpenDocument"
              "OC\\Preview\\MP4"
              "OC\\Preview\\MKV"
              "OC\\Preview\\Movie"
              "OC\\Preview\\RIFF"
              "OC\\Preview\\AVIF"
              "OC\\Preview\\JXL"
            ];

            trusted_domains = [
              "cloud.${domain}"
              #"10.0.0.179"
              #"192.168.100.18"
              #"192.168.100.19"
              #"nextcloud"
            ];
            trusted_proxies = [
              #"cloud.${domain}"
              "10.0.0.183"
              #"192.168.100.18"
              #"192.168.100.19"
              #"nextcloud"
            ];
          };
          extraApps = {
            inherit (config.services.nextcloud.package.packages.apps)
              contacts
              calendar
              tasks
              notes
              #onlyoffice
              richdocuments
              end_to_end_encryption
              #files_markdown
              guests
              polls
              whiteboard
              ;
          };
          extraAppsEnable = true;
        };
        #services.resolved.enable = true;
        networking = {
          firewall.allowedTCPPorts = [ 80 ];
          firewall.enable = false;
          useHostResolvConf = true;
          #useHostResolvConf = lib.mkForce false;
          defaultGateway = {
            address = "10.0.0.1";
          };
        };
        system.stateVersion = "26.05";
      };
  };
  #------------------------------------------------------------------------------
  #services.onlyoffice = {
  #  enable = true;
  #  hostname = "localhost";
  #  port = 7633;
  #  # TODO Remove secret
  #  securityNonceFile = "${pkgs.writeText "nixos-test-onlyoffice-nonce.conf" ''
  #    set $secure_link_secret "nixostest"; # Make this longer and more complex
  #  ''}";
  #  allowLocalConnections = true;
  #};
  services.collabora-online = {
    enable = true;
    port = 9980; # default
    settings = {
      # Rely on reverse proxy for SSL
      ssl = {
        enable = false;
        termination = true;
      };

      # Listen on loopback interface only, and accept requests from ::1
      net = {
        listen = "loopback";
        post_allow.host = [ "::1" ];
      };

      # Restrict loading documents from WOPI Host nextcloud.example.com
      storage.wopi = {
        "@allow" = true;
        host = [ "cloud.luminlapid.com" ];
      };

      # Set FQDN of server
      server_name = "editors.luminlapid.com";
    };
  };
  #------------------------------------------------------------------------------
  # onlyoffice through luminlapid.com
  #containers.onlyoffice = {
  #  autoStart = true;
  #  privateNetwork = true;
  #  #hostAddress = "192.168.100.16";
  #  #localAddress = "192.168.100.17"; # Go to http://192.168.100.17 to view the website
  #  hostBridge = "br0";
  #  localAddress = "10.0.0.178/24"; # Go to http://192.168.100.19 to view the website

  #  bindMounts = {
  #    #/path/in/container
  #    #"/var/lib" = {
  #    #  hostPath = "/var/lib"; # /path/on/host
  #    #  isReadOnly = false;
  #    #};
  #    #You can add more bindMounts here
  #  };

  #  config =
  #    {
  #      config,
  #      lib,
  #      ...
  #    }:
  #    {
  #      environment.systemPackages = [
  #        # Only add packages here if they cannot be added to user.blogger.packages
  #        # due to policy of least permissions
  #      ];

  #      services.onlyoffice = {
  #        enable = true;
  #        hostname = "editors.${domain}";
  #        port = 7633;
  #        # TODO Remove secret
  #        securityNonceFile = "${pkgs.writeText "nixos-test-onlyoffice-nonce.conf" ''
  #          set $secure_link_secret "nixostest";
  #        ''}";
  #        allowLocalConnections = true;
  #        jwtSecretFile = "${pkgs.writeText "secret_key" "haha"}";
  #      };
  #      networking = {
  #        firewall.enable = false;
  #        #firewall.allowedTCPPorts = [ 7633 ];
  #        useHostResolvConf = true;
  #        defaultGateway = {
  #          address = "10.0.0.1";
  #        };
  #      };
  #      system.stateVersion = "26.05";
  #    };
  #};
  #------------------------------------------------------------------------------

  environment.etc."nextcloud-whiteboard-admin-pass".text = ''
    JWT_SECRET_KEY=haha
  '';
  services.nextcloud-whiteboard-server = {
    enable = true;
    secrets = [ "/etc/nextcloud-whiteboard-admin-pass" ];
    settings = {
      NEXTCLOUD_URL = "https://cloud.luminlapid.com";
    };
  };

  #------------------------------------------------------------------------------
  # Matrix Synapse Chat Server
  services.postgresql = {
    enable = true;
    ensureDatabases = [ "mydatabase" ];
    ensureUsers = [
      {
        name = "matrix-synapse";
      }
    ];
    authentication = pkgs.lib.mkOverride 10 ''
      #type database  DBuser  auth-method
      local all       all     trust
    '';
  };
  services.matrix-synapse = {
    enable = true;
    settings.server_name = domain;
    # The public base URL value must match the `base_url` value set in `clientConfig` above.
    # The default value here is based on `server_name`, so if your `server_name` is different
    # from the value of `fqdn` above, you will likely run into some mismatched domain names
    # in client applications.
    settings.public_baseurl = "https://matrix.${domain}";
    settings.listeners = [
      {
        port = 8008;
        bind_addresses = [ "::1" ];
        type = "http";
        tls = false;
        x_forwarded = true;
        resources = [
          {
            names = [
              "client"
              "federation"
            ];
            compress = true;
          }
        ];
      }
    ];
  };
  #------------------------------------------------------------------------------
  # Personal blog through luminlapid.com
  containers.blog = {
    autoStart = true;
    privateNetwork = true;
    hostAddress = "192.168.100.10";
    localAddress = "192.168.100.13"; # Go to http://192.168.100.13 to view the website
    bindMounts = {
      "/home/blogger/blog" = {
        #/path/in/container
        hostPath = "/home/nixos/luminlapid"; # /path/on/host
        isReadOnly = false;
      };
      # You can add more bindMounts here
    };

    config =
      {
        config,
        lib,
        ...
      }:
      {
        environment.systemPackages = [
          # Only add packages here if they cannot be added to user.blogger.packages
          # due to policy of least permissions
        ];

        users = {
          # Define a user account. Don't forget to set a password with ‘passwd’.
          users.blogger = {
            password = "welcome";
            isNormalUser = true;
            description = "Blogger";
            #createHome = true;

            #extraGroups = [ "networkmanager" "wheel" ];
            packages = [
              (pkgs.python313.withPackages (
                python-pkgs: with python-pkgs; [
                  # select Python packages here
                  pandas
                  numpy
                  requests
                  pyngo
                  django
                  django-types
                  django-extensions
                  django-phonenumber-field
                  nbconvert
                ]
              ))
            ];
          };
        };

        systemd.services.django = {
          #services.django = {
          description = "Django Development Server";
          after = [ "network.target" ];
          wants = [ "network.target" ];
          serviceConfig = {
            WorkingDirectory = "/home/blogger/blog";
            ExecStart = "/etc/profiles/per-user/blogger/bin/python /home/blogger/blog/manage.py runserver 0.0.0.0:8000"; # Change the port if needed
            #ExecStart = "${pkgs.bash}/bin/bash -c 'echo \"Hello!\" >> /home/blogger/blog/log.txt; exec python3 manage.py runserver 0.0.0.0:8000 >> /home/blogger/blog/log.txt 2>&1'";
            Restart = "always";
            User = "blogger";
            Environment = ""; # Set your Django settings
          };
          #wantedBy = ["default.target"];
          wantedBy = [ "multi-user.target" ];
        };

        networking = {
          firewall.allowedTCPPorts = [ 8000 ];

          # Use systemd-resolved inside the container
          # Workaround for bug https://github.com/NixOS/nixpkgs/issues/162686
          useHostResolvConf = lib.mkForce false;
        };

        services.resolved.enable = true;

        system.stateVersion = "25.05";
      };
  };
  #------------------------------------------------------------------------------

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;
  # Enable SFTP
  services.openssh.allowSFTP = true;

  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;ontainers.<name>.localAddress

  # Create a reverse proxy for luminlapid via nginx
  services.nginx.enable = true;
  services.nginx.additionalModules = [
    pkgs.nginxModules.dav # Needed for webdav
  ];
  services.nginx.appendHttpConfig = ''
    # For webdav
    dav_ext_lock_zone zone=davlock:10m timeout=300;
    # Fix proxy_headers_hash warning
    proxy_headers_hash_max_size 1024;
    proxy_headers_hash_bucket_size 128;
    server_names_hash_max_size 1024;
    server_names_hash_bucket_size 128;
  '';
  services.nginx = {
    clientMaxBodySize = "999999M";
    virtualHosts = {
      "cloud.${domain}" = {
        forceSSL = true;
        enableACME = true;
        locations = {
          "/" = {
            #proxyPass = "http://192.168.100.19/";
            proxyPass = "http://10.0.0.179/";
            #proxyPass = "http://nextcloud:7766/";
            proxyWebsockets = true;
            extraConfig = ''
              proxy_set_header X-Forwarded-Host $host;
            '';
          };
          #"/onlyoffice/" = {
          #  # onlyoffice
          #  proxyPass = "http://10.0.0.178/";
          #  #proxyPass = "http://localhost:7633/";
          #  proxyWebsockets = true;
          #  extraConfig = ''
          #    proxy_set_header X-Forwarded-Host $host;
          #  '';
          #};
          "/whiteboard/" = {
            proxyPass = "http://localhost:3002/";
            proxyWebsockets = true;
          };
        };
        #acmeRoot = "/var/lib/acme/nc.${domain}";
        #useACMEHost = "luminlapid.com";
        #serverName = "nc.${domain}";
        #root = "/var/lib/nextcloud";
      };
      "editors.${domain}" = {
        enableACME = true;
        forceSSL = true;
        locations."/" = {
          proxyPass = "http://[::1]:${toString config.services.collabora-online.port}";
          proxyWebsockets = true; # collabora uses websockets
        };
      };
      #"nextcloud".listen = [
      #  {
      #    #addr = "192.168.100.19";
      #    port = 7766;
      #  }
      #];
      "${domain}" = {
        default = true;
        forceSSL = true;
        enableACME = true;
        #acmeRoot = "/var/lib/acme/${domain}";
        #useACMEHost = "luminlapid.com";
        #serverName = "${domain}";
        serverAliases = [ "www.${domain}" ];
        locations = {
          "/" = {
            proxyPass = "http://192.168.100.13:8000";
            #proxyPass = "http://127.0.0.162:7631";
            proxyWebsockets = true;
          };
          "/calibre" = {
            # EPUB content server
            # The slash on the end ensure url passed to calibre-server starts
            # with / instead of /calibre-server
            proxyPass = "http://192.168.100.15:8383/";
            #proxyPass = "http://192.168.100.20:8383/";
            #proxyWebsockets = true;
          };
          "/radicale/" = {
            # Calendar (CalDAV) and Contacts (CalDav) server
            # The slash on the end ensure url passed to radicale starts
            # with / instead of /calibre-server
            proxyPass = "http://127.0.0.4:5232";
            extraConfig = ''
              proxy_set_header  X-Script-Name /radicale;
              proxy_set_header  X-Forwarded-For $proxy_add_x_forwarded_for;
              proxy_pass_header Authorization;
            '';
          };
          # Note taking server
          "/joplin-andrew" = {
            root = "/"; # This is what the URL starts with
            # Combined with the user-endered URL "/joplin-andrew
            # we arrive at the final URL "/joplin-andrew"
            # that gets passed throught the proxy
            proxyPass = "http://127.0.0.4:7854";
          };
          "^~/static/" = {
            root = "/";
            tryFiles = "$uri =404";
          };
          #"/nextcloud/" = {
          #proxyPass = "http://127.0.0.163/";
          #};
        };
      };
      "search.${domain}" = {
        forceSSL = true;
        enableACME = true;
        locations = {
          "/" = {
            proxyPass = "http://localhost:8090/";
          };
        };
      };
      "matrix.${domain}" =
        let
          fqdn = "matrix.${domain}";
          baseUrl = "https://${fqdn}";
          clientConfig."m.homeserver".base_url = baseUrl;
          serverConfig."m.server" = "${fqdn}:443";
          mkWellKnown = data: ''
            default_type application/json;
            add_header Access-Control-Allow-Origin *;
            return 200 '${builtins.toJSON data}';
          '';
        in
        {
          enableACME = true;
          forceSSL = true;
          # It's also possible to do a redirect here or something else, this vhost is not
          # needed for Matrix. It's recommended though to *not put* element
          # here, see also the section about Element.
          locations = {
            "/".extraConfig = ''
              return 200;
            '';
            # This section is not needed if the server_name of matrix-synapse is equal to
            # the domain (i.e. example.org from @foo:example.org) and the federation port
            # is 8448.
            # Further reference can be found in the docs about delegation under
            # https://element-hq.github.io/synapse/latest/delegate.html
            "= /.well-known/matrix/server".extraConfig = mkWellKnown serverConfig;
            # This is usually needed for homeserver discovery (from e.g. other Matrix clients).
            # Further reference can be found in the upstream docs at
            # https://spec.matrix.org/latest/client-server-api/#getwell-knownmatrixclient
            "= /.well-known/matrix/client".extraConfig = mkWellKnown clientConfig;
            # Forward all Matrix API calls to the synapse Matrix homeserver. A trailing slash
            # *must not* be used here.
            "/_matrix".proxyPass = "http://[::1]:8008";
            # Forward requests for e.g. SSO and password-resets.
            "/_synapse/client".proxyPass = "http://[::1]:8008";
          };
        };
    };
  };

  # Automated certificate authority for luminlapid.com
  security.acme = {
    acceptTerms = true;
    defaults.email = "andrew.jeffrey.johnson@gmail.com";
    #certs."${domain}" = {
    #  group = config.services.nginx.group;
    #  webroot = "/var/lib/acme/luminlapid.com";
    #  extraDomainNames = [
    #    "nc.${domain}"
    #  ];
    #};
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "24.11"; # Did you read the comment?
}
