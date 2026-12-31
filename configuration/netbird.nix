{ ... }:
{
  services.netbird.enable = true;

  # NetBird needs resolved for split DNS (match domains).
  services.resolved.enable = true;
  # Leave mDNS (.local) to Avahi; two mDNS responders on one host conflict.
  services.resolved.settings.Resolve.MulticastDNS = "no";
}
