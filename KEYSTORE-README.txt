Android signing keystore — backup (encrypted)
=============================================

File: clinic-keystore-backup.jks.enc
Size: 2736 bytes
SHA-256 (of the encrypted file): 14d5d658e1625ff1f8725e4535c7b9ed1cba35de655ee84149dc571514f813ec

This is the keystore that signs the clinic app APK (package com.drislam.clinic).
Without it, no future APK can be installed as an update over the one already on the phone:
Android only accepts an update signed with the same key.

Certificate SHA-256: A8:B5:E1:28:00:D2:5A:B7:1A:16:9C:D2:7E:6D:A2:B7:30:D6:15:1A:46:8C:89:36:2B:F5:B8:36:E7:C3:DA:6F

How to decrypt (OpenSSL 3):
  Put the passphrase on its own line in a file, for example pass.txt, then:
  openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 -in clinic-keystore-backup.jks.enc -out clinic.jks -pass file:pass.txt
  Delete pass.txt afterwards.

The passphrase is NOT in this repository. It is stored in the Instinct vault under:
  "Clinic APK signing keystore (clinic.jks) — backup password"

Keystore facts:
  alias:        clinic
  store pass:   same value as the passphrase above
  key pass:     same value
  format:       JKS (PKCS12-compatible reader works too)
  key:          RSA 2048, SHA256withRSA, valid until 2054

Signing an APK with it:
  apksigner sign --ks clinic.jks --ks-pass pass:<passphrase> --key-pass pass:<passphrase> --out app.apk app-unsigned.apk
