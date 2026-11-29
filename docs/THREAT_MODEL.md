# THREAT_MODEL — Aura
| Area | Threat | Control |
| Identity | device theft | optional FaceID/TouchID gate, Keychain, no cloud account required |
| Mic | permission abuse | explicit request, denied → text fallback, no background record |
| Documents | security-scoped URL leak | bookmark + startAccessing, copy to app sandbox, picker only |
| Memory | prompt injection via docs | local retrieval only, no auto-execute, user-approved extract |
| Cloud | data exfiltration | default local, per-request consent, redaction, no logs of raw prompts |
| Supply chain | dep confusion | SPM pinned, no private pods |
No compliance claims. Retention: user-deletable, export is JSON+files, delete wipes SwiftData + FTS + Keychain.
