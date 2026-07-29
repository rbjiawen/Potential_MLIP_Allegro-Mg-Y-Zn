# VASP PAW pseudopotential specification
#
# The complete POTCAR is not distributed because it is governed by the VASP
# license agreement. Licensed VASP users should concatenate the component
# datasets in the exact order listed below.

exchange_correlation: PBE
dataset_order:
  1:
    titel: PAW_PBE Mg 13Apr2007
    source: Mg/POTCAR
    sha256: a90315392b5cf46bd986ff2010bfd53a40dec98e36f8d1f6277412e9d0e81a9f
  2:
    titel: PAW_PBE Y_sv 25May2007
    source: Y_sv/POTCAR
    sha256: 5e7f7496c6fa99024fec326bcd60dcee8ff7e886f9613d31da35c685a538a036
  3:
    titel: PAW_PBE Zn 06Sep2000
    source: Zn/POTCAR
    sha256: 501fddbd8274dd8e9725d4f3de27861d7f1e553a7e18441bc79fed8f346e7f23

combined_potcar_sha256: e7b2bca4e5c9f3c802e26aa7f8f5fe8f69c02d5ddd42516f9114e491d50b1061
