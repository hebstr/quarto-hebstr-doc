# Enrichir le gabarit Word de `hebstr-doc`

Note de conception, 2026-07-23. Décisions et cadrage d'implémentation arrêtés le 2026-09-15 ; toutes les étapes de la « Décomposition » sont livrées sauf l'étape 3. Les octets de gabarit cités plus bas datent chacun de leur étape.
`PLAN.md` cite l'étape 3 de « Cadrage d'implémentation » par son numéro : une étape exécutée de la « Décomposition » garde le sien.
Se rattache à l'item « DOCX validation » de [PLAN.md](../plan/PLAN.md).

## D'où vient cette note

Le format `hebstr-doc-docx`, déclaré depuis v1.0, n'avait jamais été validé. Le premier rendu réel, la planche `demo/tbls.qmd` du paquet R `hebstr` contre l'ancien `template.dotx`, a montré pourquoi il fallait reconstruire le gabarit plutôt que le retoucher (chiffres dans « Mesures de référence (2026-07-23) ») :

- il portait dix images et un objet OLE, résidus du document Word dont il dérivait, que Pandoc recopiait dans chaque rendu ;
- 35 des 49 styles que Pandoc émet y manquaient, recomptés le 2026-09-09 par `w:name`, la clé que Pandoc lit (`rules/docx.md`, « Routing ») ; le premier comptage, par `w:styleId`, en donnait 48 ;
- il justifiait le corps sans déclarer `w:autoHyphenation`.

La géométrie, 6,2958 pouces de texte utile, est un contrat pour le paquet `hebstr`, qui y mesure la largeur de ses tableaux : `README.md`, « Word output ».

## `.docx` contre `.dotx`

Même conteneur OOXML, mêmes parties (`styles.xml`, `settings.xml`, `numbering.xml`, `theme1.xml`, `fontTable.xml`).
La différence tient à une chaîne, le type de contenu déclaré pour `word/document.xml` dans `[Content_Types].xml` :

| | type de contenu |
|---|---|
| `.docx` | `application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml` |
| `.dotx` | `…wordprocessingml.template.main+xml` |

Conséquence côté Word : un double-clic sur un `.dotx` crée un **nouveau document fondé dessus** au lieu d'ouvrir le fichier ; l'éditer demande un « Ouvrir » explicite. C'est une protection contre l'édition accidentelle du gabarit, pas une différence de format.

Conséquence côté Pandoc : aucune. Vérifié sur le rendu de contrôle, le document produit depuis un `.dotx` déclare bien `document.main+xml`. Pandoc lit les parties et réécrit le type ; le `.dotx` en entrée ne contamine pas la sortie.

Les deux conviennent donc comme `reference-doc`. Le `.dotx` est le choix cohérent pour un fichier qui n'est jamais un livrable, et il est déjà en place : rien à changer.

## Cadrage d'implémentation (2026-09-15)

Arrêté avec l'utilisateur avant tout code. Chaque fait ci-dessous est mesuré le 2026-09-15 sur le gabarit du dépôt, le `reference.docx` de Pandoc 3.10 (`quarto pandoc --print-default-data-file reference.docx`), la copie installée chez md-nesrine et son rendu `docs/2026-09-06_rapport-stat.docx`.

### Faits qui contraignent la refonte

- **Le `reference.docx` de Pandoc ne porte aucune géométrie** : son `sectPr` n'a ni `pgSz` ni `pgMar`, et `docx_page_width()` (`R-hebstr/R/opts.R`) abandonne sur « declares no page geometry ». Reporter la géométrie est donc la condition pour ne pas casser `hebstr`, pas un réglage.
- **Quarto écrit toutes les légendes de float en `ImageCaption`**, avec un `jc left` direct : le mécanisme et la parade sont dans l'en-tête de `filters/docx-caption.lua`.
- **Quarto respecte la position demandée, mesuré le 2026-09-15** : sur la sonde, figure Markdown légende après l'image, tables Markdown et `gt` légende avant ; chez md-nesrine, la Figure 1 (flowchart, `fig-cap-location: top` à `index.qmd:195`) sort légende avant l'image et les Figures 2 à 7, au défaut `bottom`, légende après. L'affirmation antérieure selon laquelle la légende de figure sortait toujours au-dessus, puis celle qui opposait figures Markdown et chunks knitr, reposaient toutes deux sur la seule Figure 1 et sont fausses. Le `cell.content:insert(1, …)` lu dans `main.lua` appartient à la branche des tables de layout.
- **Le sous-titre de `str_fig()` disparaît en DOCX** : `R-hebstr/R/str_helpers.R` émet `{title}<br><span class='quarto-float-subcaption'>{note} {acro}</span>`, du HTML brut que l'écrivain DOCX supprime, si bien que la note se colle au titre, en gras (« Titre. Sous-titre… »).

### Décisions

La police, la géométrie, la page de garde et la règle de légende par position sont dans `README.md`, « Word output », et le mécanisme des légendes dans l'en-tête de `filters/docx-caption.lua`. Reste ici ce qu'aucun des deux ne porte.

- **Reportés du gabarit actuel** : numérotation Word des titres, couleur `#1B4377` et tailles des titres (16/14/13/12 pt, gras, titre 4 en italique), numéro de page centré en pied masqué en première page.
- **Légendes** : les noms Pandoc `Table Caption` et `Image Caption` sont réutilisés malgré leur sens désormais positionnel, Pandoc les émettant aussi hors Quarto.
- **Sous-titre de légende** : un style de caractère `Caption Subtitle` a d'abord été retenu, puis **renversé le 2026-09-15** au profit d'un paragraphe à part sous `Table Caption Subtitle` ou `Image Caption Subtitle`, `basedOn` la légende de même position. Le style de caractère sortait gras sous Word (Figure 7 du rapport md-nesrine v4.3.0), là où LibreOffice honorait son `b val=0` ; ECMA-376 §17.7.3 ne dit pas ce que vaut un `val=0` explicite dans le XOR de la bascule `b`.
  Écartés : titre en `Strong` sur des légendes non grasses (le gras quitte les styles, et un relecteur qui retape une légende le perd) ; run OpenXML brut portant `w:b w:val="0"` en formatage direct (sérialisation manuelle des inlines).
  Hypothèse fragile, que seul Word tranche : que Word honore `b val=0` hérité par `basedOn`.
  **Depuis la revue adversariale du 2026-10-29, `tests/docx-template-assert.py` asserte la résolution elle-même** : `b val=0` doit se résoudre à `0`, `false` ou `off` le long de `basedOn` pour les deux styles de sous-titre, mesuré rouge sur un gabarit dont on retire les deux `<w:b w:val="0"/>` (le sous-titre hérite alors le `<w:b/>` de `Caption`, et les quatre conditions de taille restaient vertes). Ce que cela couvre est la reconstruction du gabarit, pas l'hypothèse : ce que Word fait d'un `b val=0` hérité reste une question de relecture Word, consignée comme dette dans [PLAN-DEFERRED.md](../plan/PLAN-DEFERRED.md), ligne « Dette de relecture Word », avec la route de capture et la présomption que les deux relectures du 2026-09-16 laissent sans la trancher.
  Retouché le 2026-09-16 après relecture Word par les styles `Table Caption Title` et `Image Caption Title`, dont l'en-tête de `docx-caption.lua` porte la raison. Écarté : `after="0"` sur toutes les légendes, qui aurait déplacé l'espacement de chaque légende du rapport. Reste à juger sous Word l'espacement sous une table `flextable`, ses cellules écrivant `spacing` en direct.
  **Légende séparée de sa table, piste abandonnée le 2026-09-16 (non essentielle, décision de l'utilisateur)** : sous Word, la légende de la Table 11 de md-nesrine restait seule en bas de page malgré le `keepNext` de `Table Caption`. Établi sous Word par des copies sondes : `keepNext` sur les lignes d'en-tête de toutes les tables `gt`/`flextable` du rapport n'y change rien ; isolées sur une page calée (témoin sans `keepNext` resté en bas), la légende suit la même table `gt` telle quelle comme sans `tblHeader`, sans `trHeight`, avec `cantSplit`, avec `keepNext` sur toutes les lignes ou sans largeur en pourcentage. La table n'est donc pas en cause : l'échec tient au contexte du rapport (titre 4, Figure 7 dans sa table enveloppe, titre 4 « Modèles de Cox », légende). Une sonde de contexte (variantes sans titre, sans figure, sans signets, enveloppe `cantSplit`) a été produite et non testée. `cantSplit` sur l'enveloppe des figures reste non vérifié, le rapport n'offrant aucune figure en bas de page. Reprendre depuis la sonde de contexte si le besoin revient, pas depuis les tables.
- **Choix par défaut annoncés sans objection** : justification sur `Body Text` plutôt que `Normal`, `Compact` (listes, cellules de table Markdown) à gauche, espacement de paragraphe actuel (6 pt avant et après) en interligne simple, couleur de lien actuelle.

### Décomposition, dans l'ordre des dépendances

1. **Socle** : livré le 2026-09-15, `tools/check-docx.R`. Il lit le fichier produit, rendu `.docx` ou gabarit `.dotx`, c'est-à-dire ce que reçoit un lecteur, et en vérifie d'un seul passage les styles, les cellules, les médias, la géométrie, la césure et les polices.
2. **Gabarit** : livré le 2026-09-15, recette `tools/build_template.py`. Six de ses choix ont un POURQUOI que le code ne porte pas : les attributs `w:themeColor`/`themeShade`/`themeTint` sont retirés des styles parce que Word les fait primer sur `w:val` ; `TOC Heading` porte `numId 0` pour ne pas hériter la numérotation de `Heading1` ; `autoHyphenation` est posé avec `hyphenationZone` juste après `defaultTabStop`, `CT_Settings` étant une séquence ordonnée (le `settings.xml` de Pandoc ne porte pas `hyphenationZone`) ; `Hyperlink` repose sur `DefaultParagraphFont` et non sur le `BodyTextChar` de Pandoc, qui porte 11 pt et les imposerait à un lien dans une légende de 10 pt ; `TOC 1` à `TOC 9` sont définis, un par style de titre (`Heading1` à `Heading9`), si bien qu'un `toc-depth` relevé jusqu'à 9 trouve son style sans reconstruction ; `updateFields` fait proposer à Word la mise à jour des champs à l'ouverture, le champ `TOC` qu'écrit Pandoc restant vide hors de Word.
   Les réglages « Jugés sous Word » par l'utilisateur le 2026-09-15 (tailles du bloc de titre, corps 11 pt en interligne 1,5) viennent de la copie retouchée de md-nesrine ; ce qui en a été écarté est dans `PLAN.md`, « DOCX batch of 2026-09-15 ». Le 2026-11-18, `Title` est passé à 24 pt et `Subtitle` à 20 pt à la demande de l'utilisateur, pas encore relus sous Word.
   2b. **Filtre de légendes** : livré le 2026-09-15, `filters/docx-caption.lua`, dont l'en-tête porte le mécanisme ; son stade `post-render` est expliqué dans `AGENTS.md`.
3. **`example.qmd` en DOCX** : déclarer le format, ajouter une petite `.bib` et une citation, une figure légendée avec sous-titre, et masquer en DOCX ce qui n'y a pas de sens (`reactable`, tabset, filetree).
   **Reportée par l'utilisateur le 2026-09-15** : le fichier n'est pas prêt pour le DOCX. Pas d'échéance.
   **Partly delivered on 2026-11-14, at the user's request**: the format is declared (`hebstr-doc-docx: default`) with no mask, so the HTML page carries its « Other Formats » link (`pages.yml` renders both formats and adds `webshot2` for the `reactable` capture). Measured the same day: render exit 0, no warning, one table, no cell ending on a `w:tbl`. Defects of the unmasked DOCX, accepted by the user: one of the two `renderings` variants of the figure, the `reactable` widget as a screenshot, `script` silent, tabs flattened into level-2 headings in the table of contents, `filetree` as a static list, the margin note as an ordinary paragraph, sentences describing HTML behaviours. Still owed: masks, the `.bib`, the figure subtitle, the reading in Word.
4. **CI** : livrée le 2026-09-15, `tests/docx-template.sh` câblé dans `render.yml` ; une sonde dédiée a été retenue plutôt que d'attendre qu'`example.qmd` rende en DOCX.
5. **Documentation et licence** : livrées le 2026-09-15, dont la section « Word output » de `README.md` et `template.LICENSE`, qui porte la provenance et la lecture du `COPYRIGHT` de Pandoc faisant du gabarit un composant GPL v2+.
6. **Vérification** : validée sous Word par l'utilisateur le 2026-09-15, sur le gabarit reconstruit et le filtre de légendes.

## La prose a déjà son style propre, `Normal` n'est qu'une racine (2026-09-15)

Tranché avec l'utilisateur le 2026-09-15 (cadrage `/cadrer`, voie « ne rien construire ») : aucun mécanisme n'est ajouté pour rattacher chaque élément à son style. Retoucher la prose se fait sur `Body Text`, jamais sur `Normal`.

### Pourquoi la question se posait

Dans le rendu de md-nesrine produit avec l'ancien gabarit, la prose et les cellules de table sortaient toutes deux en `Normal` : `BodyText` (36) et `FirstParagraph` (27) y étaient pendants, donc rendus en `Normal` par Word. Retoucher la prose revenait à retoucher les tables.

`Normal` est le style de paragraphe par défaut (`w:default="1"`), pris par tout paragraphe qui ne nomme aucun style, et la racine de l'héritage : dans `template.dotx`, `Body Text`, les titres, `Title`, `Caption`, `Figure`, `Footnote Text` et `Bibliography` sont `basedOn="Normal"`. Il ne porte que `suppressAutoHyphens` et un espacement de 6 pt avant et après (`build_styles()` dans `tools/build_template.py`).

### Ce que mesure le rendu md-nesrine sur le gabarit reconstruit

Mesuré le 2026-09-15 sur `md-nesrine/docs/2026-09-06_rapport-stat.docx` rendu à 10:13 contre la copie installée, md5 `4fcdc8cf` identique au gabarit du dépôt. Aucun `pStyle` pendant.

```
| Élément | Style | Paragraphes |
|---|---|---|
| Prose | Body Text / First Paragraph | 36 / 27 |
| Listes | Compact | 11 |
| Titres | Heading1 à Heading4 | 45 |
| Légendes | Table Caption / Image Caption | 15 / 6 |
| Images de float | Figure / Captioned Figure | 1 / 6 |
| Cellules flextable dans un float | Normal | 1 016 |
| Cellules d'une flextable hors float | Normal | 10 |
| Paragraphes de 1 pt de docx-cell-paragraph.lua | Normal | 15 |
| Champ de table des matières | Normal | 1 |
```

La prose ne porte aucun formatage direct (deux italiques et quatre `rStyle` de lien). Les cellules `flextable` écrivent en direct `jc`, `spacing` (avec `line` sur 952 des 1 016), `ind`, `rFonts`, `sz`, `color`, `b`, `i` : une retouche de police, taille, couleur, alignement ou espacement de `Normal` ne les atteint pas. Passent encore la langue et donc la césure, le crénage, le contrôle des veuves et orphelines, et l'interligne des 64 paragraphes qui ne le fixent pas.

`Compact` hérite de `Body Text` : une retouche de police ou de couleur de la prose atteint les listes et les cellules de table Markdown, pas leur alignement ni leur espacement, que `Compact` fixe. Voulu, une liste se lisant comme de la prose.

### Voies écartées

- **Détacher `Compact` de `Body Text`** (le rattacher à `Normal` en recopiant ses valeurs) : rendu identique, mais valeurs dupliquées et toute retouche de prose à faire deux fois. Ne se justifie que si les listes doivent cesser de suivre la prose.
- **Poser un style nommé sur les cellules `flextable` par un filtre** réécrivant le XML brut, sur le modèle de `docx-cell-paragraph.lua` : rapiécerait du XML tiers, ce que la décision `gt` du 2026-09-11 ([DESIGN-DOCX-GT-WIDTH.md](DESIGN-DOCX-GT-WIDTH.md), « Voies écartées ») refuse déjà, et le style resterait sans effet visible, le formatage direct de `flextable` primant.
- **Nommer le style côté R par `word_style`** (`officer::fp_par()`, `flextable` 0.10.1) : impossible sous Quarto, `flextable:::knit_to_wml` remettant `word_style` à `NA` pour toute table passée par knitr, ce que le NEWS de `flextable` annonce (« ignored if flextable is process by 'rmarkdown' or 'quarto' »).

### Ce qui ferait rouvrir

La décision tient tant que `flextable` écrit sa typographie en formatage direct dans chaque cellule. Si une version cessait d'écrire `rFonts` ou `sz`, les retouches de `Normal` atteindraient de nouveau les tables ; laisser `Normal` neutre reste alors la parade, avant tout mécanisme.
Documenté le 2026-09-15 dans la section « Word output » de `README.md`, par une phrase plutôt qu'un tableau : la prose en `Body Text` et à retoucher là, `Normal` racine de l'héritage. Un tableau complet recopierait `build_template.py` et se périmerait sans qu'aucun test le signale.

## A loose list item takes a named style, and `Normal` stays bare (2026-10-24)

Decided with the user on 2026-10-24 (`/design`), as a new case rather than the reopening trigger named in "Ce qui ferait rouvrir" above, which is a `flextable` change.
A post-quarto filter on the `docx:` block alone wraps each `Para` of each list item in a `custom-style` Div naming a new paragraph style `List Item`, `basedOn` `Compact` with the inter-item spacing restored to `Normal`'s 6 pt so the loose gap survives.
Only a `Para` of an item is wrapped: a nested list is reached when the filter visits it in turn, and a code block carries its own `Source Code`.
`Normal` gains nothing.
`Bibliography` gains `w:sz 18` (9 pt) in the same build pass, the user's own call, no design owed: it is `basedOn` `Normal` and declares no size, so it rendered at the `docDefaults` 12 pt like the styleless items.

### Pandoc drops its own body style wherever the paragraph already carries properties

A loose list item (a blank line between items) comes out as a paragraph holding `w:numPr` and no `w:pStyle` at all, where a tight item, being a `Plain`, takes `Compact`.
Measured on `eds-prise/docs/csi/2026-10-03_prise_csi.docx` rendered against the installed 1.7.0, 2026-10-24, and reproduced on a two-list probe through `quarto pandoc` 3.10 against `template.dotx`, where the loose items come out `['numPr']` and the tight ones `['pStyle:Compact', 'numPr']`.
So the style is not missing from the gabarit: the writer skips it.

The gap that leaves is wider than the size the request named, `Normal` carrying neither of the two properties `Body Text` holds:

```
| Shape | Style | Size | Line | Alignment |
|---|---|---|---|---|
| Prose | Body Text / First Paragraph | 11 pt | 1.5 | justified |
| Tight list item | Compact | 11 pt | 1.5 | left |
| Loose list item | none, so Normal | 12 pt | single | left |
```

Indentation is not part of it, contrary to the brief that opened this design: `Compact` fixes `spacing` and `jc` and no `w:ind`, a list's indentation coming from the numbering level, which reaches a styleless item as surely as a styled one.

### A filter leaves the `flextable` hedge standing where a size on `Normal` spends it

The two routes each overturn one half of "La prose a déjà son style propre" above, and the half matters.
A size on `Normal` would overturn "laisser `Normal` neutre reste la parade": the hedge against a `flextable` that stops writing its own typography becomes a value, and the fallback for 1 233 cell paragraphs changes with it.
The filter overturns "aucun mécanisme n'est ajouté pour rattacher chaque élément à son style", for one element, and leaves `Normal` bare, so prose retouching stays on `Body Text` and the hedge survives.
The "Voies écartées" of that section do not cover this filter: the one rejected there wrote a style onto `flextable` cells, third-party XML where direct formatting wins anyway, while this one edits Pandoc's own AST before the writer and the style does land.

The repository precedent is `docx-caption.lua`, which already styles the other family of paragraphs Quarto and Pandoc leave unstyled, and does it through a `custom-style` Div so Pandoc writes a single `w:pPr`; `docx-cell-paragraph.lua` is the precedent for the post-quarto, docx-only wiring.

### Rejected

- **`w:sz 22` on `Normal`.** Measured reach on the csi report, 2026-10-24: of the 1 274 styleless paragraphs, only 50 runs carry no direct `w:sz`, 49 of them in the 23 loose items and 1 in an empty paragraph, so every `flextable`/`gt` cell is immune today. Disqualified on two counts rather than on its reach: it closes the size gap alone, leaving the item single-spaced where the prose is 1.5, and it spends the hedge. By inheritance it would also drop `Heading4` to the body size, that style declaring none (`Heading5` to `Heading7`, `Figure`, `CaptionedFigure`, `Definition` and `DefinitionTerm` are in the same case, unused or image-bearing in that report), so it would owe explicit sizes in the same pass.
- **The typography on the numbering levels**, where "this paragraph is a list item" is already expressed. Dead, measured on the same render: the output's lists resolve to `abstractNum` 991 and 99411, which Pandoc generates per document, while `template.dotx` carries only `abstractNum` 1 (headings) and 990 (Pandoc's bullet base), used by 7 of the 23 items.
- **`Body Text` as the target style**, which the probe used: it justifies the item, against the 2026-09-15 default "`Compact` (listes, cellules de table Markdown) à gauche".
- **`Compact` itself**: its 1.8 pt spacing collapses the gap between items, so a loose list would render tight and the author's blank lines would be discarded rather than honoured.
- **Leaving the gabarit alone and treating a loose list as an authoring choice.** A blank line between items is ordinary Markdown, the loose/tight distinction is invisible in HTML, which differs in margins and not in size, and nothing warns: the rule would have to hold in every consumer document forever.
- **Word's built-in `List Paragraph` as the style name**, over the custom `List Item`: the familiar name for a reviewer editing in Word, but it drags its own latent definition, whose `contextualSpacing` is what collapses the loose gap.

### What the route rests on

Pandoc writing a `custom-style` Div's `pStyle` **beside** a list item's `numPr` rather than instead of it, which nothing documents and which is the inverse of the behaviour that causes the defect.
Tested 2026-10-24 on the installed pandoc 3.10, reference-doc `template.dotx`: the probe's loose items come out `['pStyle:BodyText', 'numPr']` through a filter of that shape, the same shape Pandoc gives a tight item, so Word meets nothing new.
If it ever changes, the item reverts to today's rendering, visibly and under the probe assertions below.
That Quarto reshapes no list before the post-quarto stage was untested until the eds-prise render, and holds: that document carries 23 paragraphs under `ListItem` against 61 under `Compact`, and none numbered without a style (measured 2026-10-24 on `docs/csi/2026-10-03_prise_csi.docx`).

### Open

- A definition list is the latent twin of this defect and is left alone: `Definition` and `DefinitionTerm` exist in the gabarit, so nothing dangles, but neither declares a size, so both render at the `docDefaults` 12 pt like the styleless items did. Measured 2026-10-24 (`rg '^: {1,3}\S'` over the `.qmd` of `~/Documents` and `~/admin`): the two projects that render DOCX, md-nesrine and eds-prise, carry no definition list, and the ones that do, among them m2-dm1 and umb-coco, declare `hebstr-doc-html` alone. Closing it is one value in `build_styles()` whenever a DOCX consumer emits one.

**The style's own payload is asserted since the adversarial walkthrough of 2026-10-29, and the four size conditions never reached it.** `List Item` holds nothing but its `w:spacing before="120" after="120"`, its size resolving from `Body Text` two levels up, so stripping that spacing left it an empty shell equal to `Compact` (36/36), the loose gap collapsed to the tight one, and the run stayed fully green including its closing "4 list items sized by a named style" line. `tests/docx-template-assert.py` now resolves the effective `w:spacing` along `basedOn` and asserts 120 twips on both sides, measured red on exactly that mutation. The same loop asserts `after="0"` on `Table Caption Title` and `Image Caption Title`, and a companion loop their `keepNext`, which is what holds a caption title to the subtitle under it.

## A level-1 heading opens its own page, and `docx-toc-break.lua` survives as a guard (2026-10-24)

Asked by the user on 2026-10-24, implemented the same day: `Heading1` carries `<w:pageBreakBefore/>`, posed between `keepLines` and `numPr`, the sequence `CT_PPrBase` holds to, gabarit rebuilt to 12 417 bytes. No other heading level takes it, `TOC Heading` having carried its own since the rebuild of 2026-09-15.

### The filter becomes a no-op where the body opens on a level-1 heading, which is every document on hand

Measured the same day on the probe rendered twice, with the filter wired and with its wiring removed: Word 16.0.20430 paginates both at 5 pages and opens the body on page 3 either way, so the 1 pt paragraph carrying a page break and the style's own break do not add up to a blank page. Word reads `pageBreakBefore` as "start at the top of a page" and is satisfied by a paragraph that already does.

The three documents that render DOCX all open their body on a level-1 heading (`eds-prise/docs/csi/2026-10-03_prise_csi.docx` on « Présentation de l'étude », `md-nesrine/docs/2026-09-19_rapport-stat.docx` on « Matériel et méthodes », `tests/docx-template-probe.qmd` on `# Section`), so the filter now changes nothing anywhere.

It is kept rather than dropped, on the repository's own precedent: `docx-cell-paragraph.lua` stayed when `docx-caption.lua` took its main case away, as the guard for a raw table something else places last in a cell. Here the filter is the only thing that opens the body on a new page when it does not start on a level-1 heading, a shape a consumer can write at any time (prose before the first heading, an abstract, a level-2 heading), and which no style can reach. Dropping it would cost a `**Breaking:**`-grade silent regression in that shape against the removal of one wired filter, one test file and one probe assertion.

### What pins it

The condition on the break *after* the table of contents is a wiring check and says so since 2026-10-29: unwiring `filters/docx-toc-break.lua` turns it red while the body still opens on a page of its own, `Heading1` carrying its own `pageBreakBefore`, which is the measurement of this very section. Its message named a pagination defect that does not exist and now names the filter that stopped running.

## A Word built-in style is exempt from the resolution check, a Pandoc one never (2026-10-24)

Found while verifying the eds-prise render of the `List Item` lot, decided and implemented the same day: `check_styles` of `tools/check-docx.R` accepts the two names listed in `builtin_styles`, `CommentReference` and `CommentText`, beside the styles the document defines.

A render carrying imported Word comments makes Pandoc write a `word/comments.xml` part, whose paragraphs take `CommentText` while the call in `word/document.xml` takes `CommentReference`: 18 of each on `eds-prise/docs/csi/2026-10-03_prise_csi.docx`. Neither `template.dotx` nor Pandoc's own `reference.docx` defines a style whose `w:name` holds « omment » or « nnotation » (measured on both), so every commented render failed the first invariant from v1.7.0 onward.

The output is not at fault. Those two are Word built-ins, resolved from its latent-style table when `styles.xml` is silent, which is what the user's Word pass of 2026-10-24 shows: the thirteen comments displayed in Word's own comment pane. A Pandoc-specific name has no such fallback, falls back to `Normal` and says nothing, which is the defect of 2026-09-15 the check exists for, so the exemption is two literal names rather than a pattern.

Defining the pair in the gabarit was rejected: it would impose a typography on a pane Word already dresses, and oblige a size and a colour nobody needs. CI never saw the failure, no probe declaring comments, and none is added: the invariant is asserted on a real consumer document, which is where the comments are.

**`word/numbering.xml` joined `content_parts` on 2026-10-29**, the walkthrough having measured that it is the only part referencing `Heading3` through `Heading8`: `word/document.xml` of the probe names `Heading1` and `Heading2` alone, while the numbering part binds all eight to the template's heading numbering. A rebuild renaming one of the six would have left that link dangling with nothing reporting it. Measured by renaming `Heading5` in the gabarit and rendering: `Heading5 (1 references)` at exit 1 with the part in the pattern, silent without it.

## What the walkthrough of 2026-10-30 on the rebuild recipe kept and what it left

Item (3) of the adversarial review queue, `tools/build_template.py` with `posit-dev:critical-code-reviewer`: 14 findings, 12 accepted and 2 noted, none rejected.
The OOXML it emits came out faithful, a rebuild from the live reference being byte-identical to the shipped binary in all 17 parts before the pass; what the pass found sits in the failure modes around it, and three of those were silent.

**The recipe now fails where it used to ship.** The archive is assembled in an `io.BytesIO` and the destination written once, at the end, so an abort leaves the shipped binary untouched: the former shape truncated it at `ZipFile(out, "w")` and `sys.exit` still ran `__exit__`, leaving a readable 15-part zip of 10 127 bytes whose `document.xml.rels` referenced an absent `footer1.xml` (measured on a copy, the `theme major font` pattern neutralised).
The `elif` dispatch became the `HANDLERS` dict, and every one of its keys is checked against the reference's own part list before anything is written, because `sub1` can only count inside a part it was handed: a key renamed to `word/theme/theme9.xml` used to exit 0 and ship a template whose major theme font was still `Aptos Display`, and now aborts naming the part.
Adding a transform therefore means adding a `HANDLERS` key, and the parts with no handler are copied as bytes rather than round-tripped through utf-8.
`rId9`, `abstractNumId="1"` and `numId="1"` are refused when the reference already holds them, the three `sub1` anchors counting the anchor rather than the id introduced; all three are free on the live reference (`rId1` to `rId8` plus `rId30`, `990` and `1000`), so the guard watches an upstream change rather than a live defect, and `FOOTER_REL_ID` is the single spelling of the first, which the guard and the inserted relationship share.
The strip of the `w:themeColor`/`themeShade`/`themeTint` attributes was the one uncounted substitution, contradicting the docstring: it goes through `sub_some` and aborts on zero, 41 attributes being removed today.
The `quarto pandoc` call names its own failures, a missing binary raising `FileNotFoundError` and not `CalledProcessError`, which is the correction L2 brought to the finding, and it carries a 60 s timeout.

**The build is reproducible, and that is the only free audit of the committed binary.** Entries are written through a `ZipInfo` fixed at 1980-01-01 with `compress_type` set on the info object, `ZipInfo` defaulting to stored: two consecutive builds are byte-identical where they used to differ at byte 11 with identical content, so `git status` after a hand rebuild is now the direct answer to « does the committed blob still match the recipe », which before took unzipping both and comparing part by part.
A future edit may not hand `writestr` a `str` name again.

**Two divergences from this note, both corrected in the code at the user's direction.** `Heading4` carried `w:iCs` alone, the complex-script italic toggle, so Latin text rendered upright against the « titre 4 en italique » of « Décisions » below, where levels 6, 7 and 9 all pair `w:i` with `w:iCs`.
And `szCs` was stranded at the sizes « Jugés sous Word » replaced on 2026-09-15: `Title` read `sz 56` against `szCs 48`, `Subtitle` and `SubtitleChar` `sz 48` against `szCs 28`, the three sites being the only ones bypassing `sz()`, which exists to hold the pair.
Both now go through `sz()`, the gabarit was rebuilt to 12 421 octets in the same pass, and `tools/check-docx.R` and `tests/docx-template.sh` are green on it.

**What the pass left, and the reading it owes.** `docProps/app.xml` has no handler and is inherited verbatim **by every render**, not only by the template: a pandoc render against `template.dotx` produces a document declaring `Microsoft Word 12.0.0`, `AppVersion 12.0000`, `Words 83`, `Lines 12`, `CharactersWithSpaces 583` and `Template Normal.dotm`, which are Pandoc's sample document's statistics, while `docProps/core.xml` is rewritten by Pandoc and the sample body is not inherited (measured 2026-10-30).
Dropping the part would take matching edits to `[Content_Types].xml` and `_rels/.rels` for a cosmetic gain, and whether Word displays those counts or recomputes them is a Word reading rather than a finding: it joins point (d) of the 2026-10-29 entry of [PLAN-DEFERRED.md](../plan/PLAN-DEFERRED.md).
The sample body of `word/document.xml` stays, its only reader being a double-click on the `.dotx`, which the section « `.docx` contre `.dotx` » above describes, and emptying it would have to preserve the `w:sectPr` that carries the geometry contract.
The `uiPriority` asymmetry of `Heading1`, which carries none where levels 2 to 9 carry `uiPriority 9` with `semiHidden` and `unhideWhenUsed`, is coherent and keeps that style in Word's gallery.
Two couplings were left as literals after measuring that `check-docx.R` nets them: the three spellings of `footer1.xml` are caught by its media check, which tests `file.exists` on every referenced target, and the `Footer` style id by its first invariant, which resolves every `w:pStyle`.
What no guard covers is a substitution that still matches while its meaning moved upstream, on the five transforms with no downstream assertion: the `.dotx` content type, the footer relationship, `COMPAT`, the heading numbering and the theme font.

## What the walkthrough of 2026-10-30 on the assertion surface kept and what it left

Item (6) of the adversarial queue, `tests/docx-template-assert.py` and `tests/docx-template-probe.qmd` with `posit-dev:critical-code-reviewer`: 13 findings, 10 accepted, 2 noted, 1 rejected.
That file was written during pass (1) of 2026-10-29 by the model auditing the surface it belongs to, and what this pass found is of the family that pass was convened for: conditions that cannot fail, and messages naming a cause the condition cannot observe.
Every condition it added was measured red under a mutation of the thing it watches, on copies of the repository under the scratchpad, the tracked tree never carrying one.

**Three Word guarantees were pinned by name and not by value.**
The four `pageBreakBefore` and `keepNext` conditions tested `inherited(...) is not None`, so a template whose `Heading1` holds `<w:pageBreakBefore w:val="0"/>` kept them green while Word gives the heading no page break; a `toggled_on` helper now serves those four beside `hyphenates` and the subtitle bold, and the attributed-off form is neither hypothetical nor foreign to this template, which carries it on `Subtitle` and `BodyText` and takes it from Word itself whenever a style checkbox is cleared.
No condition read a resolved alignment at all, where `Figure` and `TableCaption` carry `jc center`, `BodyText` carries `jc both`, and `docx-caption.lua` exists precisely to move the centring off the wrapper column and onto the style: the style names in `EXPECTED` do not pin what a style carries, and `tools/check-docx.R` resolves no alignment, so a rebuild dropping one of the three left all seven `ok` lines standing (measured on three mutants of the rendered package, green before and red after, `CaptionedFigure` reddening with `Figure` along `basedOn`).
A spacing was read as one attribute off the nearest `w:spacing`, where Word resolves `w:before` and `w:after` one by one: the condition still failed, with a wrong number in its message, reporting `None` where `ListItem` resolves `Compact`'s 36.

**One documented filter branch was reached by no render.**
`docx-caption.lua` clears the column alignment Pandoc writes on every paragraph of a surviving sub-float row, and the probe reached no such row: `layout-nrow: 2` gives one single-cell row per panel and the lift takes every one of them, so the render carried four tables and no layout table at all.
The branch rested on `test_a_layout_row_of_several_cells_loses_its_column_alignment`, which proves the transform and not that the shape still reaches the filter, which is what every render probe of this repository exists to close.
`fig-columns` is the shape added, a sub-float pair under `layout-ncol: 2`, and the two conditions on it are that exactly one such row survives and that no paragraph of its cells carries a direct alignment.
With `unalign` neutralised the second goes red, on four paragraphs, and so do the per-caption direct-alignment conditions of the pair's own two sub-captions, where the first stays green, the row surviving either way; a probe losing the pair reddens the first instead, beside the caption set and the anchor set.
The cheaper route, one condition in `tests/docx-cell.sh`, which already renders the shape, was rejected: its assertions live in a heredoc that matches none of the three Python hooks of `prek.toml`, which is the state the extraction of 2026-10-29 undid for the template probe.

**The carve-out that shape required was wrong on first write, and the project's own rule caught it.**
Its two sub-captions legitimately sit in a `w:tc`, so the body-level condition had to exempt that row; keyed on `iter()` over descendants, the exemption swallowed six one-cell wrappers with the lift neutralised, each holding a nested table and a caption of its own.
Keyed on the table's own rows and their own cells, the same neutralised lift reddens eleven nesting conditions, the new pair's two among them, so the guarantee that a float sits at body level is intact for every one-cell wrapper.

**Two probe shapes carried no condition**, which is the shape pass (1) was convened to find and closed four of: the footnote and the title block.
Their only reader was `check_styles` of `tools/check-docx.R`, which resolves a style reference and requires no shape, so deleting either from the probe cost the resolution of `FootnoteText`, `Title`, `Subtitle` and `Author` with nothing going red.
One condition each now, read on `word/footnotes.xml` and on the first three body paragraphs, and `Subtitle` joined the subtitle bold-off loop; a probe stripped of both reddens on exactly those two.

**Three messages named a cause the condition cannot observe.**
The cell condition said "which Word refuses to open", where its own `blocks()` steps over the runless 1 pt paragraph `docx-cell-paragraph.lua` appends, so it fires on packages Word opens: with the lift neutralised, `check_cells` of `tools/check-docx.R` passed its own `every w:tc ends on a w:p` check on the render while this one fired seven times on the same file, and the refusal is that R check's to name.
The icon condition said the icons "reach word/media", where it counts `w:drawing` extents in the body.
The exempted-callout condition blamed the guard for a probe change: with `#nte-x` removed, the callout flattens, its body reaches body level, and the old message read "an exempted callout reached body level, so the guard no longer holds", the opposite diagnosis; the identifier is now read in the staged probe like the layout row, and the body-level branch runs only while it is there.

**What it left.**
An empty caption title would crash both `.index` calls rather than fail with a line naming it, and that stays: no shape of this probe produces a runless caption, `hebstr::str_fig("")` exists at none of fourteen call sites, and both cross-model levels judged the guard unowed.
A panel float whose overall caption sat above its sub-floats would fall through the three position branches and report "a caption with no figure or table beside it"; the probe carries no top-located panel caption, and the branch is owed only if it ever gains one.
One finding was refuted rather than noted: the `len(CALLOUT_FLOW)` in the success line cannot over-report, every unmatched callout appending a failure and `sys.exit(1)` running before the print.

**The unit of the callout icon was wrong in three places and is corrected**: 152400 EMU a side is 16 px, which is 12 pt, Quarto scaling the pixel size by `dpi/96` and Pandoc dividing it back, so the extent is dpi-invariant.

## What the probe's conditions rest on

Two shapes of the probe are read in its source rather than in the render, because no output-side condition can read their removal as a probe change.
A flattened layout row and two ordinary body-level figures render alike, which is what `docx-layout-flatten.lua` is for and what cost `tests/docx-cell.sh` its own coverage once ([PLAN-DEFERRED.md](../plan/PLAN-DEFERRED.md), row of 2026-09-16).
An identifier dropped from a callout flattens it, which the exempted-callout condition would report as a guard that no longer holds, the opposite diagnosis.

Both branches of Quarto's callout renderer wrap the callout in a table whose left border is 3 pt (`w:sz` 24), and the simple branch puts the type icon in the body at 152400 EMU a side; no figure of the probe has either measure.
Exactly one of each is owed, by the callout the identifier guard exempts, and that count keeps an upstream change to either value from satisfying the two conditions.
The title and body conditions of `CALLOUT_FLOW` close the rest: without them, every callout condition before them passes on a probe that lost its flattened callouts, and without the body entries a flatten that dropped the callout's content passes too.

The caption pairing walks the body flow from each caption in both directions and stops at a float bookmark, which bounds what a caption may pair with.
A caption met on the way belongs to another float, and the one closing a panel float is the caption of the group, which no single image sits beside: hence the `None` image of « Panel caption » in `EXPECTED`.

## Hors périmètre

- La reproduction pixel du thème HTML. Word n'a ni SCSS ni mode sombre ; l'objectif est la cohérence typographique, pas l'identité.
- Le style des tableaux eux-mêmes, produits par flextable en formatage direct et non par un style Word nommé (décision de `R-hebstr/.claude/TBL-DOCX.md`). Le gabarit n'a pas à styler `Table`.
- La coloration syntaxique, pour une raison voisine : Pandoc écrit lui-même ses styles de code depuis le thème de coloration (`rules/docx.md`, « Measured defects »). Que Pandoc laisse gagner un style de même nom posé dans le gabarit ou l'écrase n'est pas mesuré, et n'a pas à l'être tant que le périmètre exclut la coloration.

## Décisions

**Tranchées le 2026-09-15 par l'utilisateur** : repartir du `reference.docx` de Pandoc plutôt que nettoyer l'ancien gabarit, qui portait en plus de ses styles un `customXml` et un `docProps/custom.xml` dont personne ne savait ce qu'ils portaient ; tester les invariants sur la sortie rendue plutôt que sur le gabarit, la sortie étant ce que reçoit le consommateur.
La voie retenue ce jour-là, « binaire assumé, invariants testés », supposait un `.dotx` édité à la main dans Word. Elle a glissé dès l'étape 2 vers une reconstruction scriptée : `tools/build_template.py` applique des substitutions comptées au `reference.docx` de Pandoc, le binaire reste commité et la CI ne le reconstruit pas.

Écartées :

- une recette en prose : elle diverge du fichier au premier oubli ;
- `styles.xml` stocké en texte et rezippé : un XML entier écrit à la main, hostile à l'itération typographique ;
- l'inspection du zip en Lua sans bibliothèque, au profit d'`officer` dans la CI, `render.yml` installant déjà R pour rendre `example.qmd`.

## Mesures de référence (2026-07-23)

Toutes obtenues sur `R-hebstr/demo/tbls.docx`, rendu contre `template.dotx`.

| | |
|---|---|
| poids du rendu | 526 Ko, dont 1 018 685 octets de `word/media` |
| images embarquées | 10, dont 0 référencée par le corps ou le pied de page |
| styles définis dans le gabarit | 76 |
| styles attendus par Pandoc et absents | 35 sur 49 (le 48 relevé ce jour-là comparait des `w:styleId`, voir plus haut) |
| `pStyle` non résolus dans le rendu | `FirstParagraph`, `ImageCaption` |
| largeur de texte | 6,2958 pouces (A4, marges 2,5 cm) |

## Mesures sur un document réel (2026-09-09)

Obtenues sur `eds-prise/index.docx`, 36 pages, rendu par `quarto render index.qmd --to hebstr-doc-docx`.
Ce rendu élargit la liste des `pStyle` non résolus que la planche d'essai donnait à deux.

| | |
|---|---|
| poids du rendu | 5,1 Mo, 27 fichiers dans `word/media` |
| `pStyle` non résolus | `Compact` 65, `BodyText` 57, `FirstParagraph` 49, `ImageCaption` 13, `Subtitle` 1, `TOCHeading` 1 |
| paragraphes retombant sur `Normal` | 186 |
| citations liées | 25 runs vers 15 ancres, toutes sous `Lienhypertexte` |
| table des matières | champ `TOC \o "1-4" \h \z \u` présent, non peuplé hors de Word |
| `w:pPr` en double | 17, un par légende de figure ou de tableau, émis par `/opt/quarto/share/filters/main.lua` et non par l'extension |
