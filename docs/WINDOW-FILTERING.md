# Window filtering

## Contexts comparison

Checked against the locally installed Contexts 3.9.0 on 2026-12-07.
Contexts is closed source; these observations are not a complete specification
of its implementation.

- A controlled AppKit fixture confirmed that Contexts lists ordinary standard
  windows, untitled standard windows, and floating standard windows without a
  close button. It did not list the fixture's `AXDialog` panels, including the
  titled panels and the panel with a close button.
- The same running cmux instance appeared once, for its actual terminal window.
  Its extra accessibility objects did not appear in Contexts.
- Read-only inspection of the installed executable found a standard-window
  check in the default tracking path, plus application-specific exceptions and
  configurable exclusion rules. It did not establish that a missing Space or
  a nonzero window layer alone is a rejection criterion.
- The [official release history](https://contexts.co/whats-new/) documents
  per-application title-pattern rules, native tab grouping, minimized/hidden
  window handling, and application compatibility fixes. Historical notes about
  ignoring untitled windows must not be treated as a blanket rule in 3.9.0:
  the untitled standard-window fixture was retained.

## WindowRail policy

The filter uses window properties, without application-name blacklists,
title-pattern blacklists, or window-size cutoffs.

1. Reject an accessibility object when the window-number API successfully
   reports zero. A failed lookup is different: keep the existing AX identity
   fallback rather than discard the window.
2. Keep standard windows regardless of their title, layer or Space membership.
3. For a dialog, reject only when all these properties are known: empty title,
   positive window layer, no Space membership, no close button, nonmodal, and
   not the focused window. This removes the observed cmux auxiliary panel.
4. Preserve dialogs if any of those properties is unknown or indicates a usable
   window. This is deliberately more permissive than the observed Contexts
   fixture behavior, to avoid removing independently usable dialogs.
5. Do not require onscreen visibility. Hidden and minimized windows remain
   eligible, and duplicate entries with the same resolved window ID are merged.

WindowRail's existing role checks still apply to unknown subroles. Space API
failures are represented separately from a successful empty membership result.
AX timeouts are not interpreted as proof that a close button is absent.

## Validation

`tools/test.sh` covers the accessory-panel case, confirmed zero IDs, unavailable
window IDs and metadata, standard floating/untitled windows, and dialogs with
titles, close buttons, focus, modal state or Space membership. Normal windows
named `Item-0` or `cmux` are retained.

The local build was also checked against the running cmux instance and the
controlled AppKit fixture: the terminal remained, duplicate cmux items were
absent, and the fixture's normal, untitled, floating, minimized and usable dialog
windows remained listed. Hiding the fixture did not remove its entries, and
selecting its normal window brought it back. The fixture was then closed.
