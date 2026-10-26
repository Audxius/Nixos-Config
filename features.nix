# Feature toggles: each one is a folder in ./features, imported only when true.
# Managed by `snow toggle <feature> [on|off]`; keep the `  name = true;` shape.
{
  niri = true;      # niri scrolling compositor (extra login session)
  noctalia = true;  # Noctalia shell (bar, launcher, notifications) for niri
}
