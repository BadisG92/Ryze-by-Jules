# Ryze by Jules - Prayer Rakat Counter

Une application iOS qui compte automatiquement le numéro de rakat pendant la prière en utilisant la détection de mouvement et fournit un retour haptique (vibrations).

## 🕌 Fonctionnalités

- **Détection automatique des mouvements de sujud (prosternation)** : Utilise les capteurs de mouvement de l'iPhone (accéléromètre et gyroscope) via CoreMotion
- **Comptage intelligent des rakats** : Compte automatiquement les sujuds et les rakats
- **Retour haptique** : Vibre autant de fois que le numéro de rakat en cours après chaque sujud
  - 1 vibration pour la 1ère rakat
  - 2 vibrations pour la 2ème rakat
  - 3 vibrations pour la 3ème rakat
  - etc.
- **Sélection de prière** : Choisissez parmi les 5 prières quotidiennes avec le nombre correct de rakats
- **Interface intuitive** : Design moderne avec SwiftUI

## 📱 Technologies utilisées

- **SwiftUI** : Framework UI déclaratif moderne
- **CoreMotion** : Détection de mouvement (accéléromètre, gyroscope)
- **UIKit Haptics** : Retour haptique (vibrations)
- **Swift** : Langage de programmation

## 📂 Structure du projet

```
Ryze-by-Jules/
├── RyzeByJulesApp.swift          # Point d'entrée de l'application
├── ContentView.swift              # Interface utilisateur principale
├── MotionManager.swift            # Gestion de CoreMotion
├── RakatCounter.swift             # Logique de détection et comptage
├── HapticManager.swift            # Gestion des vibrations
├── Info.plist                     # Configuration et permissions
└── README.md                      # Documentation
```

## 🚀 Installation et Configuration

### Prérequis

- **macOS** avec Xcode 14.0 ou supérieur
- **iOS 15.0** ou supérieur comme cible de déploiement
- **iPhone physique** (les simulateurs ne supportent pas CoreMotion et les vibrations)

### Étapes d'installation

1. **Ouvrir Xcode**

2. **Créer un nouveau projet iOS App**
   - Sélectionnez "Create a new Xcode project"
   - Choisissez "iOS" → "App"
   - Cliquez sur "Next"

3. **Configurer le projet**
   - **Product Name** : `Ryze by Jules`
   - **Team** : Sélectionnez votre équipe de développement
   - **Organization Identifier** : `com.yourdomain` (remplacez par votre domaine)
   - **Bundle Identifier** : Sera automatiquement `com.yourdomain.Ryze-by-Jules`
   - **Interface** : SwiftUI
   - **Language** : Swift
   - **Storage** : None (ou SwiftData si vous voulez ajouter la persistance)
   - Cliquez sur "Next"

4. **Importer les fichiers source**
   - Glissez-déposez tous les fichiers `.swift` dans le projet Xcode
   - Remplacez le fichier `Info.plist` existant par celui fourni
   - Assurez-vous que tous les fichiers sont ajoutés à la target principale

5. **Configurer les capacités**
   - Sélectionnez votre projet dans le navigateur
   - Allez dans l'onglet "Signing & Capabilities"
   - Assurez-vous que "Automatically manage signing" est activé
   - Sélectionnez votre équipe de développement

6. **Vérifier Info.plist**
   - Assurez-vous que la clé `NSMotionUsageDescription` est présente avec une description appropriée

7. **Connecter un iPhone physique**
   - Les simulateurs ne supportent pas CoreMotion et les vibrations
   - Connectez votre iPhone via USB
   - Faites confiance à votre ordinateur si demandé

8. **Compiler et exécuter**
   - Sélectionnez votre iPhone comme destination
   - Cliquez sur le bouton "Run" (▶️) ou appuyez sur Cmd+R

## 🎯 Utilisation

1. **Lancer l'application**
2. **Sélectionner votre prière** parmi les options :
   - Fajr (2 rakats)
   - Dhuhr (4 rakats)
   - Asr (4 rakats)
   - Maghrib (3 rakats)
   - Isha (4 rakats)

3. **Commencer votre prière**
   - L'application détectera automatiquement vos mouvements
   - À chaque fin de sujud (quand vous remontez), l'iPhone vibrera autant de fois que le numéro de rakat en cours

4. **Terminer la prière**
   - Appuyez sur "Terminer la prière" pour arrêter la détection

## 🔧 Comment ça marche

### Détection de mouvement

L'application utilise CoreMotion pour accéder aux données de l'accéléromètre et du gyroscope. Elle analyse l'accélération verticale pour détecter :

1. **Descente en sujud** : Accélération négative importante sur l'axe vertical
2. **Remontée du sujud** : Accélération positive importante sur l'axe vertical

#### 📱 Détection indépendante de l'orientation (Innovation clé !)

**L'application fonctionne quelle que soit l'orientation du téléphone dans votre poche !**

Contrairement aux applications simples qui détectent uniquement l'axe Y ou Z du téléphone, cette application utilise une technique avancée :

1. **Utilisation du vecteur de gravité** : CoreMotion fournit le vecteur de gravité qui pointe toujours vers le centre de la Terre, peu importe l'orientation du téléphone

2. **Projection vectorielle** : L'application projette l'accélération de l'utilisateur sur l'axe vertical défini par la gravité (produit scalaire)
   ```swift
   verticalAcceleration = -(acceleration · gravityNormalized)
   ```

3. **Résultat** : Que votre téléphone soit :
   - À plat dans votre poche avant
   - Vertical dans votre poche arrière
   - Incliné dans votre poche latérale
   - Dans n'importe quelle orientation

   **La détection fonctionnera toujours !** 🎯

Cette technique garantit que seul le mouvement vertical réel (descente/montée de votre corps) est détecté, indépendamment de l'orientation du téléphone.

### Comptage des rakats

- Chaque prière contient plusieurs rakats
- Chaque rakat contient 2 sujuds (prosternations)
- L'application compte les sujuds et incrémente le compteur de rakat après chaque paire

### Vibrations haptiques

- Utilise `UIImpactFeedbackGenerator` pour créer des vibrations
- Vibre avec un intervalle de 0.5 seconde entre chaque vibration
- Le nombre de vibrations correspond au numéro de la rakat actuelle

## ⚙️ Paramètres de détection

Les seuils de détection peuvent être ajustés dans `RakatCounter.swift` :

```swift
private let prostrationThreshold: Double = -0.6  // Seuil de descente en sujud
private let risingThreshold: Double = 0.5        // Seuil de remontée
private let stabilityThreshold: Double = 0.2     // Seuil de stabilité
private let minPositionDuration: TimeInterval = 0.5  // Durée minimale d'une position
```

## 🐛 Dépannage

### L'application ne détecte pas les mouvements

- Assurez-vous d'utiliser un **iPhone physique** (pas un simulateur)
- Vérifiez que l'application a la **permission d'accéder aux capteurs de mouvement**
- Essayez d'ajuster les seuils de détection dans `RakatCounter.swift`

### Pas de vibrations

- Vérifiez que le mode silencieux n'est pas activé
- Assurez-vous que votre iPhone supporte les vibrations haptiques
- Les vibrations haptiques ne fonctionnent pas dans le simulateur

### Détection trop sensible ou pas assez

- Ajustez les valeurs des seuils dans `RakatCounter.swift`
- Augmentez `prostrationThreshold` pour une détection moins sensible
- Diminuez `risingThreshold` pour détecter plus facilement la remontée

## 🔮 Améliorations futures possibles

- [ ] Persistance des données (historique des prières)
- [ ] Statistiques et graphiques
- [ ] Rappels de prière avec intégration du calendrier islamique
- [ ] Support de l'Apple Watch
- [ ] Calibration personnalisée des seuils de détection
- [ ] Sons et adhans personnalisables
- [ ] Mode sombre / clair
- [ ] Support de plusieurs langues
- [ ] Widget iOS
- [ ] Intégration avec HealthKit

## 📝 Notes importantes

- **Position de l'iPhone** : Vous pouvez placer l'iPhone **dans n'importe quelle poche** (avant, arrière, latérale) et dans **n'importe quelle orientation** - la détection s'adapte automatiquement ! Assurez-vous simplement que le téléphone bouge avec votre corps pendant la prière.
- **Calibration** : Les premiers essais peuvent nécessiter des ajustements des seuils selon votre style de prière et votre vitesse de mouvement
- **Batterie** : L'utilisation continue des capteurs peut consommer de la batterie, mais la consommation reste raisonnable pour la durée d'une prière

## 📄 Licence

Ce projet est un projet personnel. Utilisez-le librement pour vos besoins personnels.

## 👨‍💻 Auteur

**Jules** - Ryze by Jules

---

**Qu'Allah accepte vos prières** 🤲

