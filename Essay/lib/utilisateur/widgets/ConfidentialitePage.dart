import 'package:flutter/material.dart';

class ConfidentialitePage extends StatelessWidget {
  const ConfidentialitePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Conditions & Confidentialité",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: const Text(
            """
Conditions d'Utilisation et Politique de Confidentialité - Teukcom

1. Conditions Générales d'Utilisation
Bienvenue sur Teukcom, une plateforme de commerce électronique permettant aux utilisateurs d'acheter, de vendre et de découvrir des produits. En utilisant notre application, vous acceptez les conditions suivantes. Veuillez les lire attentivement.

1.1 Acceptation des Conditions
En accédant à ou en utilisant l'application Teukcom, vous vous engagez à respecter les présentes Conditions d'Utilisation. Si vous n'acceptez pas ces conditions, vous ne devez pas utiliser l'application.

1.2 Inscription et Véracité des Informations
Âge Réel : Lors de l'inscription, vous devez fournir votre âge réel. Cet âge sera utilisé pour filtrer les contenus et produits disponibles sur la plateforme (par exemple, restriction de certains produits pour les mineurs). Fournir un âge erroné ou falsifié est strictement interdit et peut entraîner la suspension ou la suppression de votre compte.
Autres Informations : Vous devez fournir des informations exactes et à jour, y compris votre nom, adresse e-mail, et autres données requises pour l'inscription ou les transactions.
Responsabilité : Toute fausse déclaration, fraude, tentative d'arnaque ou activité illégale sera signalée aux autorités compétentes.

1.3 Utilisation de la Plateforme
Activités Autorisées : Vous pouvez utiliser Teukcom pour acheter, vendre ou consulter des produits.
Activités Interdites :
- Publier des produits illégaux, contrefaits ou non conformes aux lois locales.
- Tenter d'arnaquer d'autres utilisateurs.
- Usurper l'identité d'une autre personne.
- Utiliser l'application pour des activités malveillantes.

Sanctions Légales : Toute tentative de fraude, d'arnaque ou de falsification intentionnelle est passible de poursuites judiciaires. Teukcom coopérera pleinement avec les autorités.

1.4 Ajout de Produits
Les utilisateurs doivent fournir des informations précises sur les produits. Les images doivent représenter fidèlement le produit. Les produits doivent respecter les lois locales.

1.5 Suspension et Résiliation
Teukcom se réserve le droit de suspendre ou de résilier votre compte en cas de non-respect des présentes conditions.

2. Politique de Confidentialité
Chez Teukcom, nous nous engageons à protéger vos données personnelles.

2.1 Données Collectées : données d'inscription, produits, transactions, techniques.
2.2 Utilisation : fournir le service, filtrage par âge, personnalisation, sécurité, amélioration.
2.3 Partage : avec les utilisateurs, autorités, ou tiers anonymisés.
2.4 Protection : sécurité (JWT, chiffrement), conservation, droits des utilisateurs.
2.5 Consentement : en utilisant Teukcom, vous acceptez cette politique.

3. Mise en Garde Légale
Toute fraude ou arnaque est strictement interdite et sera poursuivie.

4. Modifications
Teukcom se réserve le droit de modifier ces Conditions.

5. Contact
Pour toute question, contactez-nous à [insérer email].
Dernière mise à jour : 25 août 2025
""",
            style: TextStyle(fontSize: 16, height: 1.5),
          ),
        ),
      ),
    );
  }
}
