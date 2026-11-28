#!/bin/bash
# cds_gui.sh <command...> -- like ../cds.sh but keeps DISPLAY (X-forwarded GUI)
exec csh -c "source ~/cshrc_618 >& /dev/null; exec $*"
