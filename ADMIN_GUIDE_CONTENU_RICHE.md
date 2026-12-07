# 📖 Guide Administrateur: Contenu Riche pour les Cours

## 🎯 Résumé

À partir de maintenant, l'application **Jurika** supporte l'affichage de contenu **riche et formaté** directement depuis Firebase:

- ✅ **Texte formaté**: gras, italique, barré
- ✅ **Titres et sous-titres** (H1 à H6)
- ✅ **Listes** (à puces et numérotées)
- ✅ **Citations** formatées
- ✅ **Formules mathématiques** (LaTeX)
- ✅ **Liens hypertexte** cliquables
- ✅ **Code** (inline et blocs)
- ✅ **Tableaux**

---

## 🚀 Démarrage Rapide

### Format Markdown de base

```markdown
# Mon Titre Principal
## Mon Sous-titre
Texte normal avec **gras**, *italique* et ***gras+italique***.

- Liste 1
- Liste 2

> Citation importante

[Lien](https://exemple.com)

Formule: $E = mc^2$
```

---

## 📐 Formules Mathématiques (LaTeX)

### Inline (dans le texte)

La concentration est: `$70-100 \text{ mg/dL}$`

**Résultat**: La concentration est: 70-100 mg/dL

### Block (multi-ligne)

```markdown
$$
f(x) = \frac{-b \pm \sqrt{b^2 - 4ac}}{2a}
$$
```

### Formules utiles pour les sciences

| Besoin | Syntaxe | Exemple |
|--------|---------|---------|
| Fraction | `\frac{a}{b}` | $\frac{a}{b}$ |
| Racine | `\sqrt{x}` | $\sqrt{x}$ |
| Exposant | `x^2` | $x^2$ |
| Indice | `x_i` | $x_i$ |
| Somme | `\sum_{i=1}^{n}` | $\sum_{i=1}^{n}$ |
| Intégrale | `\int_{a}^{b}` | $\int_{a}^{b}$ |
| Grec | `\alpha \beta \gamma` | $\alpha \beta \gamma$ |

---

## 📝 Exemples Complets

### Exemple 1: Raisonnement juridique fictif

```markdown
# Analyse d'un cas fictif

## Étapes

1. **Faits**: Identifier les éléments utiles
2. **Question**: Formuler le problème à étudier
3. **Sources**: Vérifier les textes applicables

> Les règles varient selon la juridiction. Vérifiez les sources officielles avant publication.
```

### Exemple 2: Plan de révision

```markdown
# Réviser une matière

| Étape | Action |
|-------|--------|
| 1 | Lire la fiche |
| 2 | Identifier les notions difficiles |
| 3 | Répondre aux quiz |
| 4 | Revoir les erreurs |

> Les contenus doivent être relus et validés avant leur diffusion.
```

### Exemple 3: Notation illustrative

```markdown
# Exemple abstrait

On note les propositions par $P$ et $Q$:

$$
P \Rightarrow Q
$$

Cette formule illustre uniquement l'affichage LaTeX et ne présente pas une règle de droit.
```

---

## ⚠️ Points Importants

### ✅ À faire

- ✓ Utiliser `# ` (espace) avant les titres
- ✓ Laisser une ligne vide entre sections
- ✓ Tester vos formules LaTeX avant publication
- ✓ Vérifier que les liens commencent par `https://`
- ✓ Utiliser `**texte**` pour le gras (pas `_texte_`)

### ❌ À éviter

- ✗ Oublier les espaces: `#Titre` ❌ (utiliser `# Titre` ✓)
- ✗ Formules incomplètes: `$x^2` ❌ (utiliser `$x^2$` ✓)
- ✗ Liens sans protocole: `[lien](google.com)` ❌ (utiliser `[lien](https://google.com)` ✓)
- ✗ Formules block sans ligne vide:
  ```
  Texte
  $$formule$$  ❌ (ajouter ligne vide)
  Autre texte
  ```

---

## 🧪 Tester Votre Contenu

### Méthode 1: Utiliser l'écran de prévisualisation

L'app inclut une page de prévisualisation (admin/content_preview_screen) où vous pouvez:
1. Écrire votre Markdown
2. Voir le rendu en temps réel
3. Copier pour Firestore

### Méthode 2: Tester localement

1. Modifiez le texte d'exemple dans Firebase
2. Lancez l'app
3. Naviguez vers un cours
4. Vérifiez l'affichage

---

## 📊 Référence LaTeX Complète

### Symboles courants

```
Alphabets: \alpha \beta \gamma \delta \epsilon
Symb math: \pm \times \div \infty \approx \neq
Logique:   \forall \exists \in \notin
Flèches:   \rightarrow \leftarrow \leftrightarrow
```

### Structures

```
Fractions:       \frac{num}{den}
Racines:         \sqrt{x} \sqrt[n]{x}
Exposants:       x^{2} x^{n}
Indices:         x_{i} a_{ij}
Fractions imbriquées: \frac{a}{\frac{b}{c}}
```

### Delimiters

```
Parenthèses:    \left( ... \right)
Crochets:       \left[ ... \right]
Accolades:      \left\{ ... \right\}
Valeur absolue: \left| x \right|
```

---

## 📞 Support

Si vous avez des questions sur la syntaxe ou des problèmes d'affichage, consultez:
- Le fichier `GUIDE_FORMAT_CONTENU.dart` dans le projet
- La page de prévisualisation (ContentPreviewScreen)
- La documentation Markdown: https://www.markdownguide.org/
- La documentation LaTeX: https://www.latex-project.org/

---

**Version**: 1.0  
**Dernière mise à jour**: 2026-07-10
