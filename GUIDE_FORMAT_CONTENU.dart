/// GUIDE POUR LES ADMINISTRATEURS: FORMAT DU CONTENU DES COURS
///
/// Ce guide explique comment formater les résumés de cours dans Firebase
/// pour que l'app les affiche correctement avec Markdown, LaTeX et liens.
///
/// =============================================================================
/// 1. TEXTE DE BASE
/// =============================================================================
///
/// - Texte normal : Écrivez simplement votre texte
/// - Ligne vide : Crée un paragraphe
/// - **Gras** : Utilisez des astérisques doubles
/// - *Italique* : Utilisez des astérisques simples
/// - ***Gras ET italique*** : Trois astérisques
/// - ~~Barré~~ : Double tilde
///
/// Exemple:
/// ```
/// L'identification des **faits utiles** est une étape *importante*.
/// La vérification des sources est ***essentielle*** à une analyse rigoureuse.
/// ```
///
/// =============================================================================
/// 2. TITRES ET SOUS-TITRES
/// =============================================================================
///
/// # Titre Principal (H1)
/// ## Sous-titre (H2)
/// ### Sous-sous-titre (H3)
/// #### H4
/// ##### H5
/// ###### H6
///
/// Exemple:
/// ```
/// # Méthode d'analyse
/// ## Présentation des faits
/// ### Question à examiner
/// ```
///
/// =============================================================================
/// 3. LISTES À PUCES
/// =============================================================================
///
/// - Item 1
/// - Item 2
/// - Item 3
///   - Sous-item 3.1
///   - Sous-item 3.2
///
/// Exemple:
/// ```
/// ## Étapes d'analyse:
/// - Présenter les faits utiles
/// - Formuler la question
/// - Rechercher les sources applicables
///   - Vérifier leur date
///   - Confirmer la juridiction concernée
/// ```
///
/// =============================================================================
/// 4. LISTES NUMÉROTÉES
/// =============================================================================
///
/// 1. Premier item
/// 2. Deuxième item
/// 3. Troisième item
///
/// Exemple:
/// ```
/// ## Étapes d'une révision:
/// 1. Lire la fiche
/// 2. Identifier les notions à retenir
/// 3. Vérifier sa compréhension avec un quiz
/// ```
///
/// =============================================================================
/// 5. CITATIONS
/// =============================================================================
///
/// > Ceci est une citation importante
/// > Elle peut s'étendre sur plusieurs lignes
///
/// > Chaque ligne commençant par > est une citation
///
/// Exemple:
/// ```
/// ## Principe de travail:
/// > "Vérifiez les sources applicables avant de publier un contenu juridique."
/// > - Consigne éditoriale
/// ```
///
/// =============================================================================
/// 6. FORMULES MATHÉMATIQUES (LaTeX)
/// =============================================================================
///
/// Formule inline (dans le texte): $E = mc^2$
///
/// Formule block (multi-ligne):
/// $$
/// f(x) = \frac{-b \pm \sqrt{b^2 - 4ac}}{2a}
/// $$
///
/// La formule block doit être sur ses propres lignes.
///
/// Exemples courants:
/// - Fraction: $\frac{a}{b}$
/// - Racine: $\sqrt{x}$
/// - Somme: $\sum_{i=1}^{n} x_i$
/// - Intégrale: $\int_{0}^{1} x^2 dx$
/// - Exposant: $x^2$
/// - Indice: $x_i$
/// - Symboles grecs: $\alpha, \beta, \gamma, \Delta$
///
/// Exemple complet:
/// ```
/// # Proposition logique fictive
///
/// Pour illustrer la notation, considérons les propositions abstraites $P$ et $Q$:
///
/// $$
/// P \Rightarrow Q
/// $$
///
/// Où:
/// - $P$ : hypothèse fictive
/// - $Q$ : conséquence fictive
/// ```
///
/// =============================================================================
/// 7. LIENS HYPERTEXTE
/// =============================================================================
///
/// [Texte du lien](https://exemple.com)
///
/// Exemple:
/// ```
/// Consultez les sources officielles de la juridiction concernée avant publication.
///
/// Ressource de démonstration:
/// - [Exemple de lien](https://example.com)
/// ```
///
/// =============================================================================
/// 8. CODE (inline ou blocs)
/// =============================================================================
///
/// Code inline: `const x = 5;`
///
/// Bloc de code:
/// ```
/// function exemple() {
///   console.log("Voici du code");
/// }
/// ```
///
/// =============================================================================
/// 9. TABLEAUX
/// =============================================================================
///
/// | Colonne 1 | Colonne 2 | Colonne 3 |
/// |-----------|-----------|-----------|
/// | Cellule 1 | Cellule 2 | Cellule 3 |
/// | Cellule 4 | Cellule 5 | Cellule 6 |
///
/// Exemple complet:
/// ```
/// ## Exemple de tableau de matières
///
/// | Matière | Exemple de contenu | Statut |
/// |---------|--------------------|--------|
/// | Droit civil | Fiche de cours | À valider |
/// | Droit pénal | Quiz de révision | À préparer |
/// ```
///
/// =============================================================================
/// 10. COMBINAISONS COMPLEXES (EXEMPLE COMPLET)
/// =============================================================================
///
/// # Analyse d'un cas fictif
///
/// ## Définition
/// Une analyse pédagogique présente les **faits utiles**, puis formule la question.
///
/// ### Étapes de travail
///
/// 1. Identifier les faits et les distinguer des opinions
/// 2. Vérifier les sources applicables à la juridiction
/// 3. Présenter un raisonnement clair avec ses références
///
/// > Cet exemple est pédagogique et ne constitue pas un conseil juridique.
///
/// =============================================================================
/// 11. ASTUCES PRATIQUES
/// =============================================================================
///
/// ✓ Utilisez des espaces vides pour séparer les sections
/// ✓ Les titres aident la navigation mentale
/// ✓ Les listes rendent le contenu scannable
/// ✓ Les citations mettent en avant les points importants
/// ✓ Les formules LaTeX doivent être exactes (testez-les!)
/// ✓ Les liens doivent être valides et commencer par http:// ou https://
///
/// =============================================================================
/// 12. ERREURS À ÉVITER
/// =============================================================================
///
/// ✗ Oublier les astérisques: Ne mettez pas gras au lieu de **gras**
/// ✗ Formules LaTeX mal fermées: $x^2 au lieu de $x^2$
/// ✗ Liens incomplets: [texte](site.com) au lieu de [texte](https://site.com)
/// ✗ Titres sans espaces: #Titre au lieu de # Titre
/// ✗ Mélanger les listes: Passez une ligne entre liste et paragraphe
///
/// =============================================================================

// Cette page de documentation est incluse pour référence administrateur
// Elle ne s'affiche pas dans l'app mais guide la création du contenu
