{
  accounts.email.accounts.migadu = {
    primary = true;

    address = "max@lysle.org";
    userName = "max@lysle.org";

    realName = "Maxwell Lysle";

    flavor = "migadu.com";

    thunderbird = {
      enable = true;
    };
  };

  accounts.email.accounts.gmail = {
    address = "maxlysle@gmail.com";
    userName = "maxlysle@gmail.com";

    realName = "Maxwell Lysle";

    flavor = "gmail.com";

    thunderbird = {
      enable = true;
    };
  };

  accounts.email.accounts.uw = {
    address = "mlysle@uwyo.edu";
    userName = "mlysle@uwyo.edu";

    realName = "Maxwell Lysle";

    flavor = "outlook.office365.com";

    thunderbird = {
      enable = true;
    };
  };

  # Self-hosted IMAP archive (Dovecot on jera, mail on the storage pool).
  # LAN address; reachable from away through Cloudflare WARP. Receive-only:
  # no SMTP, so replies go out through the default (Migadu) server.
  # Self-signed cert: accept the exception once, after checking the SHA-256
  # fingerprint starts 54:DC:79:E0 and ends 92:7A:D8.
  accounts.email.accounts.dovecot = {
    address = "max@lysle.org";
    userName = "max";
    realName = "Maxwell Lysle";

    imap = {
      host = "192.168.1.65";
      port = 993;
      tls.enable = true;
    };

    thunderbird = {
      enable = true;
      # Archive only: keep Thunderbird from creating Trash/Sent/Drafts/
      # Templates/Archives folders on the server.
      settings = id: {
        # Delete immediately instead of moving to Trash (0 mark, 1 Trash, 2 delete)
        "mail.server.server_${id}.delete_model" = 2;
        # No copy of sent mail on this account
        "mail.identity.id_${id}.fcc" = false;
        # Drafts and templates go to Local Folders, not the server
        "mail.identity.id_${id}.drafts_folder_picker_mode" = "1";
        "mail.identity.id_${id}.draft_folder" = "mailbox://nobody@Local%20Folders/Drafts";
        "mail.identity.id_${id}.tmpl_folder_picker_mode" = "1";
        "mail.identity.id_${id}.stationery_folder" = "mailbox://nobody@Local%20Folders/Templates";
        # No "Archive" button folder
        "mail.identity.id_${id}.archive_enabled" = false;
      };
    };
  };
}
