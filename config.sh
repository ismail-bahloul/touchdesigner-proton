# What gets built. Sourced by prepare.sh and build.sh.
NAME=TD-Proton11-19-beta3
GE_REPO=https://github.com/GloriousEggroll/proton-ge-custom
GE_TAG=GE-Proton11-19
# Newer than the one GE ships: updated for Wine 11
NVCUDA_COMMIT=b00c75a5a0310ead49311ccfdd10131fbfdc841b

# Not in $HOME on purpose: build paths end up in the binaries.
# Needs about 25 GB.
WORK=${WORK:-/var/tmp/touchdesigner-proton}
