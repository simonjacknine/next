# Feedback QR code

The existing copy-link popup includes a reusable inserted frame with a 256×256
black/white QR texture and a localized phone-scanning hint. The URL field and
Select link action retain their existing behavior. Both link and QR encode
`https://feedback.jacknine.org/`. The texture is bundled in the universal ZIP;
the addon makes no network request and has no runtime QR dependency.

Regenerate after changing FEEDBACK_URL in UI.lua:

```sh
python -m pip install qrcode==8.2 Pillow==11.3.0 zxing-cpp==2.3.0
python tools/generate_feedback_qr.py
```

The generator uses integer module sizes, a white quiet zone of at least four
modules, medium error correction and an uncompressed 24-bit power-of-two TGA.
It decodes the saved TGA with independent zxing-cpp before reporting success.
Neither dependency nor generator is included in the addon package.

XERJ lookup for `StaticPopup_Show insertedFrame` was unavailable (XERJ is not
installed). Fallback inspection used local rg and the Blizzard native UI sources:

- [StaticPopup.lua](https://github.com/Gethe/wow-ui-source/blob/live/Interface/AddOns/Blizzard_StaticPopup/StaticPopup.lua):
  StaticPopup_Show accepts an inserted frame as its fifth argument; closing the
  dialog hides and releases it.
- [GameDialog.lua](https://github.com/Gethe/wow-ui-source/blob/live/Interface/AddOns/Blizzard_StaticPopup_Game/GameDialog.lua):
  SetupInsertedFrame reparents/shows the frame and the popup layout anchors it.
- Equivalent inserted-frame support was checked in the local Classic Era source.

Automated tests cover insertion/reuse, localized hint refresh, retained URL copy
behavior and inclusion of the exact texture bytes in the universal package.
Client rendering and scanning a real display still require an in-game check.

## Copy diagnostics

**Copy diagnostics** captures the state when the player presses the button.
Next! closes the link dialog before opening the selection so it can reuse the
same native popup slot. Press **Ctrl+C** or **Cmd+C** to copy. **For form**
restores the original selection if the player clicks into the text or edits it.
**Full report** selects the complete support report from the same capture.
The `last.*` fields describe the last
targeting action recorded by Next!. The other fields describe the client,
settings and integrations at capture time. Optional fields are omitted when
their values are unavailable. The addon sends nothing when the player copies.

The portal can import `decodeNextDiagnostics` from
`tools/feedback-diagnostics.mjs` in its form and submission handler. It returns
`null` for an empty optional field and a flat object of validated fields for a semicolon-delimited
`NEXT2` string or an intact pipe-delimited `NEXT1` string. The new separator
avoids WoW formatting escapes in the copy dialog. The decoder accepts an
escaped dot before an addon's version suffix when copied through Markdown. It rejects unknown or
repeated fields, invalid values, unsupported formats, and input longer than 4096 characters. Store the
decoded object with the private report and exclude it from the public issue
template. Wiring the decoder into the portal requires the portal source.

### Form compatibility in 1.9.18

The public form bundle checked for [#134](https://github.com/simonjacknine/next/issues/134)
defines an older NEXT2 field list. The default selection omits the WoW-Pro
and OpenXP status, version and setting fields, `wowProError`, `trackerError`
and the unsupported `jaJP` locale. The full report preserves those fields.
Keep both copies until the form and submission handler accept the full schema.
The public bundle alone cannot confirm the server's validation behavior.

The client source in Hated WoW MCP shows `StaticPopup_OnClick` calling
`OnAlt` before closing the original dialog. `GameDialogMixin:SetupEditBox`
applies `maxLetters` before selection. Size the field for the full report
even when the shorter form text is initially selected.

## Tracker states

For 1.9.7 the six existing tracker fields accept the following values. The
decoder continues to accept older NEXT1 and NEXT2 reports. Update the form
and submission handler with the repository decoder before releasing the
addon. Older strict decoders reject the additional tracker values.

| Value | Meaning |
| --- | --- |
| `missing` | No installation or active row detected |
| `available` | Addon metadata present without a loaded tracker |
| `disabled` | Next! tracker buttons disabled by settings |
| `enabled` | Buttons enabled without a shown or combat-hidden assignment |
| `active` | A button is shown |
| `hidden` | Combat has hidden a button that still has an assigned quest |

These states describe the Next! buttons. The payload includes no additional
fields, quest titles, unit identifiers or local error reports.

## WoW-Pro reads

Starting in the 1.9.17 preview, a failed WoW-Pro read sets `WoWPro=error` and
`wowProError` to one of `IsEnabled`, `Leveling.IsEnabled`, `ActiveStepIndex`
or `QIDsInTable`. The latter field is absent after recovery and while the
integration is disabled. Next! never exports the exception text or guide data.
Update both the form and submission handler to the current decoder before
release. Older strict decoders will reject reports containing the new fields.
