#!/usr/bin/env bash

PLAYLIST_NAME="$1"

if [ -n "$PLAYLIST_NAME" ]; then
    osascript <<EOF
        on insertTrack(sortedTracks, trackInfo)
            set insertAt to (count of sortedTracks) + 1
            repeat with i from 1 to count of sortedTracks
                set existingTrack to item i of sortedTracks
                if (diskNum of trackInfo < diskNum of existingTrack) or ¬
                    ((diskNum of trackInfo is diskNum of existingTrack) and ¬
                        (trackNum of trackInfo < trackNum of existingTrack)) then
                    set insertAt to i
                    exit repeat
                end if
            end repeat

            if insertAt > (count of sortedTracks) then
                set end of sortedTracks to trackInfo
            else if insertAt is 1 then
                set sortedTracks to {trackInfo} & sortedTracks
            else
                set sortedTracks to (items 1 thru (insertAt - 1) of sortedTracks) & ¬
                    {trackInfo} & (items insertAt thru (count of sortedTracks) of sortedTracks)
            end if
            return sortedTracks
        end insertTrack

        tell application "Music"
            set sourcePlaylist to playlist "$PLAYLIST_NAME"
            if sourcePlaylist is missing value then
                return "Playlist not found"
            end if

            set tempPlaylistName to "Temporary Shuffle"

            -- Remove existing temporary playlist if it exists
            try
                set tempPlaylist to playlist tempPlaylistName
                delete tempPlaylist
            end try

            -- Create new temp playlist
            set tempPlaylist to make new user playlist with properties {name:tempPlaylistName}

            -- Collect tracks by album, regardless of their order in the source playlist
            set albumData to {}
            repeat with aTrack in (get tracks of sourcePlaylist)
                set aTrack to contents of aTrack
                set albumName to album of aTrack
                if albumName is not missing value and albumName is not "" then
                    set diskNum to disc number of aTrack
                    set trackNum to track number of aTrack

                    set foundAlbum to false
                    repeat with i from 1 to count of albumData
                        set albumEntry to item i of albumData
                        if albumName is albumName of albumEntry then
                            set trackItems to trackItems of albumEntry
                            set end of trackItems to {diskNum:diskNum, trackNum:trackNum, trackRef:aTrack}
                            set item i of albumData to {albumName:albumName, trackItems:trackItems}
                            set foundAlbum to true
                            exit repeat
                        end if
                    end repeat

                    if not foundAlbum then
                        set end of albumData to {albumName:albumName, trackItems:{{diskNum:diskNum, trackNum:trackNum, trackRef:aTrack}}}
                    end if
                end if
            end repeat

            -- Give each album a random value, then select the lowest remaining value.
            set remainingAlbums to {}
            repeat with albumEntry in albumData
                set albumEntry to contents of albumEntry
                set end of remainingAlbums to {albumName:albumName of albumEntry, trackItems:trackItems of albumEntry, randomValue:(random number from 1 to 100000)}
            end repeat

            repeat while (count of remainingAlbums) > 0
                set chosenIndex to 1
                set chosenValue to randomValue of item 1 of remainingAlbums
                repeat with i from 2 to count of remainingAlbums
                    set candidateValue to randomValue of item i of remainingAlbums
                    if candidateValue < chosenValue then
                        set chosenIndex to i
                        set chosenValue to candidateValue
                    end if
                end repeat

                set albumEntry to item chosenIndex of remainingAlbums
                set albumTrackList to trackItems of albumEntry
                set sortedTracks to {}
                repeat with trackInfo in albumTrackList
                    set sortedTracks to my insertTrack(sortedTracks, contents of trackInfo)
                end repeat

                repeat with trackInfo in sortedTracks
                    set theTrack to trackRef of trackInfo
                    duplicate theTrack to tempPlaylist
                end repeat

                if (count of remainingAlbums) is 1 then
                    set remainingAlbums to {}
                else if chosenIndex is 1 then
                    set remainingAlbums to items 2 thru (count of remainingAlbums) of remainingAlbums
                else if chosenIndex is (count of remainingAlbums) then
                    set remainingAlbums to items 1 thru (chosenIndex - 1) of remainingAlbums
                else
                    set remainingAlbums to (items 1 thru (chosenIndex - 1) of remainingAlbums) & ¬
                        (items (chosenIndex + 1) thru (count of remainingAlbums) of remainingAlbums)
                end if
            end repeat

            set shuffle enabled to false
            set player position to 0
            play tempPlaylist

        end tell
EOF
fi

echo "🎶 Music"
echo "---"

osascript -e 'tell application "Music" to get name of playlists' 2>/dev/null | tr ',' '\n' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//' | grep -vE '^(Library|Music|Internet Songs|Temporary Shuffle)?$' | while read -r playlist; do
    echo "$playlist | bash=$0 param1=\"${playlist}\" terminal=false refresh=true"
done
