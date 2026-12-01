# M1 journey optimisation: current vs proposed (Dec 2026)

Proposed changes to the Spice Money adhikari M1 onboarding journey to cut CPV (physical shop verification) rejections, from Swati Tyagi's approach note "M1 Journey Optimization" (Google Doc `1TSFduqrFu3n7VRoD10iHUtia6eb_87fdW1EyfsfPGeE`).

| Folder | What's in it |
|---|---|
| `app/` | Flutter demo app of the proposed flow (mocked backend). Package `com.example.spice_m1_demo`, installs beside the real app. |
| `screens/` | `screens.html`: 11 current screens (rebuilt from the v6.6.62 AOB7 layouts) + 9 proposed screens (Helix tokens). `png/` holds the 2x renders used in the deck; `shoot.mjs` re-renders them. |
| `deck/` | `M1_Journey_Optimisation_Current_vs_Proposed.pptx` (15 slides, Michael spice mode) and `build.js` that builds it. |
| `build/` | Cloud build recipe: `setup_toolchain.sh` (Flutter 3.50.1 + Android SDK) and `mirror.gradle` (Gradle init script that routes Maven Central through Google's mirror). |
| `note/` | The current and proposed flowcharts from the approach note. |

The current flow itself is mapped in `flows/02-adhikari-onboarding.md`.

Figma: "M1 Journey Optimisation – Current vs Proposed" (file `pMdkURVqyFMk6pOBK0Zm8A`) holds all screens as image frames plus the generated art (verification agent, 5 step icons).

Names, pincodes, distributor IDs, rejection rates, amounts and coordinates in the app and screens are made up.
