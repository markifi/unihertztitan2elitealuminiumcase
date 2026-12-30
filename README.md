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

<img width="800" height="1019" alt="metal version" src="https://github.com/user-attachments/assets/6984bc88-b0d8-4575-826c-7734ccf2b3b8" />
<img width="800" height="1019" alt="motorcycle metal version" src="https://github.com/user-attachments/assets/0929794e-0d1b-47c8-a88d-0afbcebd5d6f" />
<img width="1201" height="950" alt="viewstl-scene (2)" src="https://github.com/user-attachments/assets/cb8c8f55-9c9b-42f6-94f6-1bc4cce3eb39" />
