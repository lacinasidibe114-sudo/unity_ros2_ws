# 🚀 DÉMARRAGE RAPIDE - HOSPIBOT + UNITY

## ⚡ Installation en 5 Minutes

### 1️⃣ Lancer le Script d'Installation

```bash
cd /chemin/vers/vos/fichiers
chmod +x install_hospibot_complete.sh
./install_hospibot_complete.sh
```

Le script va :
- ✅ Vérifier ROS2 et Python3
- ✅ Installer Flask et Flask-CORS
- ✅ Créer le package `hospibot_interface`
- ✅ Configurer les fichiers
- ✅ Créer les scripts de lancement

### 2️⃣ Copier le Code Python

Copiez le fichier `hospibot_web.py` (fourni) dans :

```
~/unity_ros2_ws/src/hospibot_interface/hospibot_interface/hospibot_web.py
```

### 3️⃣ Compiler le Package

```bash
cd ~/unity_ros2_ws
colcon build --packages-select hospibot_interface
source install/setup.bash
```

### 4️⃣ Configurer Unity

**Vérifiez votre hiérarchie Unity** :

```
SampleScene
├── Robot                              ← GameObject principal
│   ├── DifferentialDriveRobot.cs     ← Scripts attachés
│   ├── ROS2CmdVelSubscriber.cs
│   ├── ROS2OdometryPublisher.cs
│   └── ROS2TFPublisher.cs
│
├── LidarSensor (enfant de Robot)      ← Capteur LiDAR
│   ├── Lidar2D.cs
│   └── ROS2LaserScanPublisher.cs
│
├── Plane                              ← Sol
└── Cubes (1-4)                        ← Obstacles
```

**Vérifiez les topics dans les scripts** :

**ROS2CmdVelSubscriber.cs** :
```csharp
private string topicName = "/diff_cont/cmd_vel_unstamped";  // ✓ Important !
```

**ROS2OdometryPublisher.cs** :
```csharp
private string topicName = "/odom";  // ✓ Doit correspondre
```

**ROS2LaserScanPublisher.cs** :
```csharp
private string topicName = "/scan";  // ✓ Doit correspondre
```

### 5️⃣ Lancer le Système

**Terminal 1 - Unity** :
```bash
# Ouvrir Unity
# Charger votre scène
# Play ▶️
```

**Terminal 2 - Vérification** :
```bash
cd ~/unity_ros2_ws
./check_topics.sh
```

Vous devriez voir :
```
✓ /diff_cont/cmd_vel_unstamped
✓ /odom
✓ /scan
✓ /tf
```

**Terminal 3 - Interface Web** :
```bash
cd ~/unity_ros2_ws
./launch_hospibot.sh
```

**Navigateur** :
```
http://localhost:5000
```

---

## 🎮 Test Rapide

### Mode Utilisateur

1. Ouvrir http://localhost:5000
2. Cliquer sur "Utilisateur"
3. Entrer votre nom (ex: "Test")
4. Cliquer "Accéder au système"
5. Sélectionner une destination (ex: "Réception")
6. Cliquer "Appeler le robot"
7. **Résultat** : Le robot Unity se déplace ! ✅

### Mode Administrateur

1. Ouvrir http://localhost:5000
2. Cliquer sur "Administrateur"
3. Login : `admin` / `admin123`
4. **Test contrôle manuel** : Cliquer sur les flèches ↑ ↓ ← →
5. **Résultat** : Le robot Unity bouge ! ✅
6. **Test carte** : Observer le robot (point vert) sur la carte
7. **Test LiDAR** : Observer les points rouges (obstacles détectés)
8. **Test waypoints** : Cliquer sur la carte pour ajouter des points

---

## 🔧 Topics ROS2 Requis

| Topic | Type | Direction | Unity Script |
|-------|------|-----------|--------------|
| `/diff_cont/cmd_vel_unstamped` | `Twist` | Web → Unity | `ROS2CmdVelSubscriber.cs` |
| `/odom` | `Odometry` | Unity → Web | `ROS2OdometryPublisher.cs` |
| `/scan` | `LaserScan` | Unity → Web | `ROS2LaserScanPublisher.cs` |
| `/tf` | `TFMessage` | Unity → Web | `ROS2TFPublisher.cs` |

---

## 📊 Flux de Données

```
┌─────────────────────┐
│   NAVIGATEUR WEB    │  http://localhost:5000
│   (Mode User/Admin) │
└──────────┬──────────┘
           │
           │ HTTP
           │
┌──────────▼──────────┐
│  HOSPIBOT INTERFACE │  Flask (Python)
│   hospibot_web.py   │
└──────────┬──────────┘
           │
           │ ROS2 Topics (DDS)
           │
┌──────────▼──────────┐
│   UNITY + ROS2      │  Simulation 3D
│   - Robot           │  - Physique
│   - LidarSensor     │  - Environnement
│   - Scripts ROS2    │  - Collisions
└─────────────────────┘
```

---

## 🐛 Dépannage Rapide

### ❌ Robot ne bouge pas

**Vérifiez** :
1. Unity en Play ▶️ ?
2. Console Unity sans erreurs ?
3. Topic cmd_vel correct ?

```bash
# Test manuel
ros2 topic list | grep cmd_vel

# Devrait afficher :
# /diff_cont/cmd_vel_unstamped
```

### ❌ Pas de données sur l'interface

**Vérifiez** :
1. Topics actifs ?

```bash
./check_topics.sh
```

2. Unity publie ?

```bash
ros2 topic echo /odom --once
ros2 topic echo /scan --no-arr --once
```

### ❌ Interface web ne démarre pas

**Solution** :

```bash
# Réinstaller Flask
pip3 install flask flask-cors --break-system-packages

# Vérifier port
sudo lsof -i :5000

# Si occupé, tuer
kill -9 <PID>

# Relancer
./launch_hospibot.sh
```

---

## ✅ Checklist Rapide

### Avant de lancer :

- [ ] ROS2 Humble installé
- [ ] Flask installé (`pip3 list | grep -i flask`)
- [ ] Package hospibot_interface compilé
- [ ] hospibot_web.py copié dans le bon dossier
- [ ] Unity : Scripts attachés au Robot
- [ ] Unity : ROS2 For Unity configuré (DDS, Domain 0)
- [ ] Unity : Topics corrects dans les scripts

### Test de fonctionnement :

- [ ] Unity Play → Pas d'erreurs console
- [ ] `./check_topics.sh` → Tous ✓
- [ ] `./launch_hospibot.sh` → Interface démarre
- [ ] http://localhost:5000 → Page s'affiche
- [ ] Mode User → Sélection destination fonctionne
- [ ] Mode Admin → Contrôle manuel fonctionne
- [ ] Carte → Robot visible (point vert)
- [ ] LiDAR → Obstacles visibles (points rouges)

---

## 🎉 Fonctionnalités Disponibles

### Mode Utilisateur 👤

- ✅ Sélection de 8 destinations hospitalières
- ✅ Navigation automatique
- ✅ Suivi de progression en temps réel
- ✅ ETA (temps d'arrivée estimé)
- ✅ Barre de progression
- ✅ Annulation possible

### Mode Administrateur 👨‍💼

- ✅ Contrôle manuel (clavier W A S D ou flèches)
- ✅ Contrôle souris (boutons directionnels)
- ✅ Carte 2D temps réel
- ✅ Visualisation LiDAR (obstacles)
- ✅ Waypoints cliquables sur carte
- ✅ Métriques (position X/Y, vitesse, orientation)
- ✅ Réglage vitesse linéaire (0.1 - 2.0 m/s)
- ✅ Réglage vitesse angulaire (0.1 - 3.0 rad/s)
- ✅ Mode SLAM (cartographie)
- ✅ Mode Nav2 (navigation autonome)
- ✅ Zoom/Pan carte
- ✅ Destinations pré-définies

---

## 📖 Documentation Complète

Pour plus de détails, consultez :

```bash
cat ~/unity_ros2_ws/INTEGRATION_UNITY_HOSPIBOT.md
```

---

## 🎯 Résumé des Commandes

```bash
# Installation
./install_hospibot_complete.sh

# Vérification topics
cd ~/unity_ros2_ws
./check_topics.sh

# Lancement interface
./launch_hospibot.sh

# Navigateur
firefox http://localhost:5000
```

---

## 🔗 Architecture Complète

```
PROJET UNITY-HOSPIBOT
├── Unity Project/
│   ├── Assets/Scripts/
│   │   ├── DifferentialDriveRobot.cs        ← Contrôle physique
│   │   ├── Lidar2D.cs                       ← Simulation LiDAR
│   │   ├── ROS2CmdVelSubscriber.cs          ← Reçoit commandes
│   │   ├── ROS2OdometryPublisher.cs         ← Publie position
│   │   ├── ROS2LaserScanPublisher.cs        ← Publie LiDAR
│   │   └── ROS2TFPublisher.cs               ← Publie transforms
│   │
│   └── Scenes/
│       └── SampleScene
│           ├── Robot                        ← GameObject
│           ├── LidarSensor                  ← Enfant Robot
│           ├── Plane                        ← Sol
│           └── Cubes                        ← Obstacles
│
└── ROS2 Workspace/
    └── src/hospibot_interface/
        ├── hospibot_interface/
        │   ├── __init__.py
        │   └── hospibot_web.py              ← Interface web complète
        │
        ├── package.xml
        ├── setup.py
        └── setup.cfg
```

---

## 💡 Conseils

1. **Toujours lancer Unity en premier** (Play ▶️)
2. **Puis vérifier les topics** (`./check_topics.sh`)
3. **Enfin lancer l'interface** (`./launch_hospibot.sh`)
4. **Ouvrir le navigateur en dernier**

5. **En cas de problème** :
   - Redémarrer Unity
   - Vérifier la console Unity
   - Vérifier les topics ROS2
   - Consulter les logs Flask

---

## 🎊 Félicitations !

Vous avez maintenant :

- ✅ Un robot simulé dans Unity avec physique réaliste
- ✅ Une communication ROS2 bidirectionnelle
- ✅ Une interface web moderne et intuitive
- ✅ Un contrôle à distance via navigateur
- ✅ Une visualisation temps réel (carte, LiDAR, métriques)
- ✅ Deux modes d'utilisation (User et Admin)

**Profitez de votre système ! 🤖🏥**

---

*Guide de Démarrage Rapide - HospiBot + Unity - Janvier 2026*
