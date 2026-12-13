#!/usr/bin/env bash
# The static data server must look up its own cached remote grid.

(
    set -e
    mkdir remote-paths
    cd remote-paths
    unset GMT_USERDIR GMT_CACHEDIR GMT_DATADIR
    # Both catalogs and grids are local fixtures. Prevent network fallback.
    export http_proxy=http://127.0.0.1:1 https_proxy=http://127.0.0.1:1 no_proxy= NO_PROXY=

    fixture_home=test-home
    grid=earth_relief_01d_g
    grid_dir=server/earth/earth_relief
    for server in oceania static; do
        data_dir="$fixture_home/.gmt"
        value=17
        if [[ "$server" == static ]]; then
            data_dir+=/static
            value=83
        fi
        mkdir -p "$data_dir/$grid_dir"
        printf '1\n# 6.1.0 or later GMT version required\n/%s/ %s.grd 01d g 1 0 1k 0 2024-01-01 - - geo Test grid\n' \
            "$grid_dir" "$grid" > "$data_dir/gmt_data_server.txt"
        printf '0\n' > "$data_dir/gmt_hash_server.txt"
        grid_path="$data_dir/$grid_dir/$grid.grd"
        HOME="$fixture_home" GMT_DATA_SERVER="$server" gmt grdmath -R0/2/0/2 -I1 "$value" = "$grid_path"
        printf '%s\n' "$grid_path" >> answer.txt
    done

    HOME="$fixture_home" GMT_DATA_SERVER=oceania gmt which -Ga "@$grid" > paths.txt
    HOME="$fixture_home" GMT_DATA_SERVER=static gmt which -Ga "@$grid" >> paths.txt
    # Server names are case-insensitive. Local inputs must still be found alongside a remote grid.
    mkdir -p "$fixture_home/.gmt/cache" "$fixture_home/.gmt/static/cache"
    printf '1 2\n' > "$fixture_home/.gmt/stations.txt"
    printf '3 4\n' > "$fixture_home/.gmt/cache/measurements.txt"
    printf '5 6\n' > "$fixture_home/.gmt/static/cache/measurements.txt"
    HOME="$fixture_home" GMT_DATA_SERVER=oceania gmt which -Ga "@$grid" stations.txt measurements.txt --GMT_DATA_SERVER=Static >> paths.txt
    printf '%s\n' "$fixture_home/.gmt/static/$grid_dir/$grid.grd" "$fixture_home/.gmt/stations.txt" "$fixture_home/.gmt/cache/measurements.txt" >> answer.txt
    # A plain input missing locally must not resolve to the server's copy.
    printf '7 8\n' > "$fixture_home/.gmt/static/cache/remote-only.txt"
    HOME="$fixture_home" GMT_DATA_SERVER=static gmt which -C @remote-only.txt remote-only.txt >> paths.txt 2> missing.log
    printf 'Y\nN\n' >> answer.txt
    # The table is remote, but -Q+f reads the user's selection file.
    printf '> first\n17\n> second\n83\n' > "$fixture_home/.gmt/static/cache/segments.txt"
    printf '0\n' > "$fixture_home/.gmt/index.txt"
    printf '1\n' > "$fixture_home/.gmt/static/cache/index.txt"
    HOME="$fixture_home" GMT_DATA_SERVER=static gmt convert @segments.txt -Q+findex.txt -T >> paths.txt
    printf '17\n' >> answer.txt
    # Windows can report absolute paths. Compare paths relative to the test directory.
    LC_ALL=C sed "s|^.*/$fixture_home/|$fixture_home/|" paths.txt > result.txt
    diff -u --strip-trailing-cr answer.txt result.txt > ../fail
)
