# VFX Unity

VFX playback components, Built-in and Universal Render Pipeline shaders, and material inspectors for Unity 2022.3. The package was tested with Unity 2022.3.62f1c1 and URP 14.0.12.

## Install with Package Manager

Add this entry to the `dependencies` object in your Unity project's `Packages/manifest.json`:

```json
"com.vfxmake.vfx-unity": "https://github.com/vfxmake/vfx-unity.git#v0.1.1"
```

You can also use **Window → Package Manager → Add package from git URL** with the same URL. Unity resolves the package's registry dependencies automatically. Choose shaders for the render pipeline your project uses.

If your project already has copies of these scripts and shaders under `Assets`, move those copies out of the project before installing. Keep copies of their `.meta` files with them. The package preserves asset GUIDs so existing Prefabs and materials can resolve the packaged assets.

## Import a Unity asset package

Download `vfx-unity-<tag>.unitypackage` from [Releases](https://github.com/vfxmake/vfx-unity/releases). In Unity, choose **Assets → Import Package → Custom Package** and select the file. Unity places the files in `Assets/LordGame/VFX/Shaders` and `Assets/LordGame/VFX/Scripts`.

Install Universal RP 14.0.12, Newtonsoft Json 3.2.2 and the built-in Animation module through Unity's Package Manager if needed. The asset package and the Git package share GUIDs, so choose one installation method per project.

Publishing a release from a tag that includes the workflow automatically builds the asset package from that tag and attaches it to the release.

## Contents

- `Scripts/` contains the playback components, texture scroll driver, exported demo player and mesh decal animator. To reference these types from your own assembly definition, add a reference to `LordGame.Vfx.Runtime`.
- `Shaders/` contains Built-in shaders, VFX shaders, post effects, fixture shaders, and the associated material inspectors.
- The shader library export and material migration menus are available in the source authoring project when its source assets are present.

## License

VFX Unity is distributed under the [PolyForm Shield License 1.0.0](LICENSE). The Unity built-in shader code is covered by its original MIT terms. See [Third-Party Notices](Third%20Party%20Notices.md).
