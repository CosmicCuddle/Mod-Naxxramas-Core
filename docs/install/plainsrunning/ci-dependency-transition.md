# Supported-stack CI transition

The previous public/Grimfeather CI definitions are retained in Git at ffebec04249d1203f24d14a32c8c021e82c99704. Historical results remain valid only for their tested revisions. The modern fork requires custom Core movement/trainer/reset hooks and Playerbots identity generation interfaces, absent in historical public pins. This change targets the owner's supported fork stack and does not assert unmodified upstream compatibility. The former latest-public workflow is explicitly renamed to supported fork compatibility. File paths are retained for test references. Future upstream-port work remains separate.

Exact dependency pins:
- Core 5780fa07cc1eb434f951a7056fbc1e006d9e92f0
- Playerbots f463701d0bab3c9be2600766c45ed63c03cfe974
- Individual Progression b7d1eaf2260b05266b29f7c30e2c5f87e87821d0
- Character Services f43bc2c98aa7a291b673158fd578be304607b5e1

All eight native workflows retain their test, compile, link and symbol checks. No runtime code, SQL, DBC or configuration changed. The dedicated Plainsrunning workflow remains unchanged. Full native reruns required; no gameplay or live deployment implied. Owner review of changed compatibility scope required before stable merge.
