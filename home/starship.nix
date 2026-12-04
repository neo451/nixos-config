{
  programs.starship = {
    enable = true;
    settings = {
      aws.disabled = true;
      gcloud.disabled = true;
      scan_timeout = 1000;
      git_branch = {
        disabled = true;
      };
      git_status = {
        disabled = true;
      };
      nodejs = {
        disabled = true;
      };
      lua = {
        disabled = true;
      };
      custom.jj = {
        when = "jj-starship detect";
        shell = ["jj-starship"];
        format = "$output ";
      };
    };
  };
}
