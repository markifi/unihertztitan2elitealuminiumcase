# unihertztitan2elitealuminiumcase
aluminium case for the unihertz titan 2 elite phone to be 3d printed

not yet tested. 
to get STL files, in openSCAD, press F6, wait for it to render, press F7 to export the file. if you prefer a command that would be:
```bash
for f in *.scad; do [ -e "$f" ] && openscad -o "${f\%.scad}.stl" "$f"; done
```
or
```powershell
Get-ChildItem *.scad | ForEach-Object { & "C:\Program Files\OpenSCAD (Nightly)\openscad.exe" -o "$($_.BaseName).stl" $_.FullName }
```

- the phone slides in from the top
- no provisions for the sim card tray, because i don't ever use it
- this is meant to be a protective case without wasting material on parts which don't need protecting
- lanyard attachment on the left side, you may want to disable this if you're not right handed (line 61)
- to be printed in 6061 aluminium
- parts needed: 2pcs M2 x 4 mm countersunk machine screws, thread locker (metal version)
- tools needed: M2 tap, T6 torx driver (or whichever type your screws are)
- attachment mounting pattern standard (AMPS) handlebar mount version for motorcycle use, also not tested this adds about 4 € to your print cost
- don't want the back openings at all? delete line 475


<img width="1201" height="950" alt="regular (6)" src="https://github.com/user-attachments/assets/7d0d6e9c-54a2-49b9-813d-6e0925ba057f" />

<img width="1201" height="950" alt="viewstl-scene (3)" src="https://github.com/user-attachments/assets/95d2a505-f94f-4f05-a16a-d6ff8820d595" />
