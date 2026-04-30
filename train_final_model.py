import os
import torch
import torch.nn as nn
from torchvision import datasets, transforms, models
from torch.utils.data import DataLoader, random_split
from collections import Counter

print("="*60)
print("🍅🥔 ENTRAÎNEMENT MODÈLE MALADIES FRUITS ET LÉGUMES")
print("="*60)

# Configuration
DATA_PATH = 'data/combined_dataset'
BATCH_SIZE = 64
EPOCHS = 20
IMAGE_SIZE = 64

# Vérifier que le dataset existe
if not os.path.exists(DATA_PATH):
    print(f"❌ Erreur: {DATA_PATH} n'existe pas")
    exit(1)

# Transformations
transform = transforms.Compose([
    transforms.Resize((IMAGE_SIZE, IMAGE_SIZE)),
    transforms.ToTensor(),
    transforms.Normalize(mean=[0.485, 0.456, 0.406], std=[0.229, 0.224, 0.225])
])

# ============================================================
# CHARGEMENT DU DATASET
# ============================================================
print("📂 Chargement du dataset combiné...")
full_dataset = datasets.ImageFolder(root=DATA_PATH, transform=transform)

# ============================================================
# ÉQUILIBRAGE DES CLASSES (AJOUT IMPORTANT)
# ============================================================

# Compter le nombre d'images par classe
class_counts = []
for i in range(len(full_dataset.classes)):
    count = sum(1 for _, label in full_dataset.samples if label == i)
    class_counts.append(count)

print(f"📊 Distribution initiale des classes :")
for i, cls in enumerate(full_dataset.classes):
    print(f"   {cls} : {class_counts[i]} images")

# Calculer les poids pour équilibrer
class_weights = 1.0 / torch.tensor(class_counts, dtype=torch.float)

# Normaliser les poids (optionnel mais recommandé)
class_weights = class_weights / class_weights.sum()

# Créer les poids pour chaque échantillon
sample_weights = [class_weights[label].item() for _, label in full_dataset.samples]

# Créer le sampler
sampler = torch.utils.data.WeightedRandomSampler(sample_weights, len(sample_weights))

print(f"✅ Dataset chargé : {len(full_dataset)} images")
print(f"📊 Classes trouvées : {full_dataset.classes}")
print(f"📈 Nombre de classes : {len(full_dataset.classes)}")
print(f"⚖️ Équilibrage activé (classes faibles surpondérées)")

# ============================================================
# DIVISION TRAIN/VALIDATION
# ============================================================
train_size = int(0.8 * len(full_dataset))
val_size = len(full_dataset) - train_size
train_dataset, val_dataset = random_split(full_dataset, [train_size, val_size])

# ⚠️ IMPORTANT : Utiliser sampler au lieu de shuffle
train_loader = DataLoader(train_dataset, batch_size=BATCH_SIZE, sampler=sampler)
val_loader = DataLoader(val_dataset, batch_size=BATCH_SIZE, shuffle=False)

print(f"🚂 Entraînement : {len(train_dataset)} images")
print(f"🔬 Validation : {len(val_dataset)} images")

# ============================================================
# CRÉATION DU MODÈLE
# ============================================================
print("\n🏗️ Création du modèle MobileNetV2...")
model = models.mobilenet_v2(pretrained=True)
model.classifier[1] = nn.Linear(model.last_channel, len(full_dataset.classes))

device = torch.device('cuda' if torch.cuda.is_available() else 'cpu')
model = model.to(device)

criterion = nn.CrossEntropyLoss()
optimizer = torch.optim.Adam(model.parameters(), lr=0.001)

print(f"📱 Device: {device}")
print("\n🚀 Début de l'entraînement équilibré...")
print("="*60)

# ============================================================
# BOUCLE D'ENTRAÎNEMENT
# ============================================================
for epoch in range(EPOCHS):
    model.train()
    running_loss = 0.0
    for images, labels in train_loader:
        images, labels = images.to(device), labels.to(device)
        
        optimizer.zero_grad()
        outputs = model(images)
        loss = criterion(outputs, labels)
        loss.backward()
        optimizer.step()
        
        running_loss += loss.item()
    
    avg_loss = running_loss / len(train_loader)
    
    # Validation
    model.eval()
    correct = 0
    total = 0
    with torch.no_grad():
        for images, labels in val_loader:
            images, labels = images.to(device), labels.to(device)
            outputs = model(images)
            _, predicted = torch.max(outputs, 1)
            total += labels.size(0)
            correct += (predicted == labels).sum().item()
    
    accuracy = 100 * correct / total
    print(f"Epoch [{epoch+1}/{EPOCHS}] - Loss: {avg_loss:.4f} - Acc: {accuracy:.2f}%")

print("\n✅ Entraînement terminé !")

# ============================================================
# SAUVEGARDE
# ============================================================
os.makedirs('output_final', exist_ok=True)
torch.save(model.state_dict(), 'output_final/final_model.pth')
print("✅ Modèle sauvegardé : output_final/final_model.pth")

with open('output_final/labels.txt', 'w') as f:
    for cls in full_dataset.classes:
        f.write(cls + '\n')
print("✅ Labels sauvegardés : output_final/labels.txt")

print("\n🎉 MODÈLE FINAL PRÊT !")
print("📁 Fichiers dans output_final/")