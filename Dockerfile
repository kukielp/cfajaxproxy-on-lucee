FROM lucee/lucee:7.0

# Auto-install the Lucee Ajax Extension.
# Lucee scans its "deploy" folder at startup and installs any .lex it finds,
# so dropping the extension here means it's installed on first boot — no admin
# clicks, no network call to the extension provider.
COPY extensions/ /opt/lucee/server/lucee-server/deploy/
