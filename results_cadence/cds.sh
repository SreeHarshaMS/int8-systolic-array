#!/bin/bash
# cds.sh <command...> -- run a command with the Cadence environment loaded
#   (sources ~/cshrc_618 in csh, then executes the command in that environment).
#   DISPLAY is cleared so batch tools never open windows on the user's X server;
#   GUI snapshots use their own Xvfb display.
unset DISPLAY
exec csh -c "unsetenv DISPLAY; source ~/cshrc_618 >& /dev/null; exec $*"
