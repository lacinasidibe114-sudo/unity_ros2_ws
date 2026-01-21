# 🚀 GUIDE D'INSTALLATION HOSPIBOT - RÉSOLUTION DU PROBLÈME

## ✅ Problème Résolu !

Le fichier `install_hospibot_complete.sh` est maintenant **correctement installé** dans votre répertoire `~/unity_ros2_ws/`.

---

## 📋 Étapes d'Installation

### 1️⃣ Ouvrir un Terminal

Sur votre machine Ubuntu, ouvrez un terminal.

### 2️⃣ Naviguer vers le Répertoire

```bash
cd ~/unity_ros2_ws
```

### 3️⃣ Vérifier la Présence du Script

```bash
ls -lh install_hospibot_complete.sh
```

**Résultat attendu** :
```
-rwxr-xr-x 1 lacina lacina 19K Jan 12 14:16 install_hospibot_complete.sh
```

### 4️⃣ Exécuter le Script d'Installation

```bash
./install_hospibot_complete.sh
```

Le script va automatiquement :
- ✅ Vérifier que ROS2 Humble est installé
- ✅ Vérifier que Python3 est disponible
- ✅ Installer Flask et Flask-CORS
- ✅ Créer le package `hospibot_interface`
- ✅ Configurer tous les fichiers nécessaires (setup.py, package.xml, etc.)
- ✅ Créer les scripts de lancement (`launch_hospibot.sh`, `check_topics.sh`)
- ✅ Générer la documentation complète

---

## 🔍 Que Faire Ensuite ?

### Étape A : Copier le Code Python

Une fois le script d'installation terminé, vous devez copier le fichier `hospibot_web.py` :

**Source** : Fichier que je vous ai fourni dans les uploads  
**Destination** : `~/unity_ros2_ws/src/hospibot_interface/hospibot_interface/hospibot_web.py`

```bash
# Copier le fichier (remplacez /chemin/vers par le bon chemin)
cp /chemin/vers/hospibot_web.py ~/unity_ros2_ws/src/hospibot_interface/hospibot_interface/
```

### Étape B : Compiler le Package ROS2

```bash
cd ~/unity_ros2_ws
colcon build --packages-select hospibot_interface
source install/setup.bash
```

### Étape C : Configurer Unity

Suivez les instructions dans le fichier `DEMARRAGE_RAPIDE.md` pour :
- Configurer votre scène Unity
- Attacher les scripts au robot
- Vérifier les topics ROS2

### Étape D : Lancer le Système

**Terminal 1 - Unity** :
```bash
# Ouvrir Unity et appuyer sur Play ▶️
```

**Terminal 2 - Vérification** :
```bash
cd ~/unity_ros2_ws
./check_topics.sh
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

## 🛠️ Dépannage

### ❌ Erreur : "ROS2 not found"

**Solution** :
```bash
# Sourcer ROS2
source /opt/ros/humble/setup.bash
```

Puis réexécutez le script.

### ❌ Erreur : "Permission denied"

**Solution** :
```bash
chmod +x ~/unity_ros2_ws/install_hospibot_complete.sh
```

### ❌ Erreur : "pip3: command not found"

**Solution** :
```bash
sudo apt update
sudo apt install python3-pip
```

---

## 📞 Commandes Utiles

```bash
# Vérifier ROS2
ros2 --version

# Vérifier Python3
python3 --version

# Vérifier Flask
pip3 list | grep -i flask

# Lister les packages ROS2
cd ~/unity_ros2_ws
colcon list

# Voir les topics actifs
ros2 topic list

# Compiler un package spécifique
colcon build --packages-select hospibot_interface
```

---

## 📚 Documentation

Après l'installation, consultez :

- **DEMARRAGE_RAPIDE.md** : Guide de démarrage rapide (5 minutes)
- **GUIDE_INTEGRATION_WEB_UNITY.md** : Guide complet et détaillé
- **INTEGRATION_UNITY_HOSPIBOT.md** : Documentation auto-générée

---

## 🎉 Félicitations !

Vous êtes maintenant prêt à :
- ✅ Installer le système HospiBot
- ✅ Configurer Unity + ROS2
- ✅ Lancer l'interface web
- ✅ Contrôler votre robot via navigateur

**Bon développement ! 🤖🏥**

---

*Guide d'Installation HospiBot - Janvier 2026*
