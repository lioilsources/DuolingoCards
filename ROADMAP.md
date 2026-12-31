# ROADMAP — DuolingoCards

Flutter appka s flashcard balíčky (swipe, prioritní opakování, IAP + Ol1n Pass) a Go pipeline na obsah.

Rozdíl mezi plánem a skutečným stavem k **31. 12. 2026**, ověřeno proti hlavní větvi repa. Co z repa ověřit nejde, je označené „neověřeno“.

## Stav

- Stav: aktivní
- Poslední commit 2026-12-31
- Sdílené balíčky: Ol1n Pass, telemetrie, žádost o hodnocení

## Zbývá

- [ ] Další balíčky podle `SKILL.md` + `docs/content-pipeline.md` (konkrétní seznam v repu není).
- [ ] `Prompts/04` „Zbývá (fáze 2)“ je zastaralé: `remote_catalog_service.dart` a `store_catalog.dart` existují, `make thumbnails/upload` v Makefile nejsou (nahrazeno `make ship`) — plán uzavřít.
- [ ] `Prompts/01` backend (S3/R2, Railway/Fly.io) překonán build-time pipeline bez backendu (`CLAUDE.md`) — neřešit.
- [ ] `Prompts/00-init`: přehrávání výslovnosti (`[ ]`) — v kódu je `tts_service.dart`/`audio_service.dart`, nejspíš hotové (neověřeno).
- [ ] Měření a hodnocení na Androidu přibylo 2026-12-31 (#43); zda sedí privacy politika a `docs/telemetry.md` (neověřeno).

## Poznámky

- Žádný zapsaný plán dalších balíčků; poslední vlna „wave 1“ (dinosauři, stroje, auta, vesmír, hračky, doprava, nástroje, lodě) je publikovaná (`git log`).

## Údržba

Po milníku odškrtni hotové, doplň nové a oprav datum. Podrobnosti patří do plánů, tady je jen výtah.
