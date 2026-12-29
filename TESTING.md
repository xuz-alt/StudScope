# Manual Studio verification (not yet run)

- Install in a new empty place, verify toolbar and dock widget open/close, no errors in Output.
- Add one anchored MeshPart, one invisible collidable Part, one unanchored Part, one enabled and one disabled emitter, one light with shadows, and one Sound. Compare counts with Explorer. Select matching rows; verify only current matching examples are selected after scan.
- Select a Model and a child together: no double counting. Clear selection and test empty selection. Delete a scanned object and click its row; no stale reference should be selected.
- Scan Workspace, save baseline, manually add a Part and rescan: delta +1 for parts. Selection scans should not use the Workspace baseline.
- Try scanning during Play: should refuse. Try resizing widget and scanning a representative large map, record wall time and responsiveness. No automatic edits to game instances should occur.
- Record actual pass/fail, Studio version and hardware. Do not publish as stable until verified.
