import os
import torch
import torch.nn as nn
from torchvision import datasets, transforms, models
from torch.utils.data import DataLoader, random_split

print("="*60)
print("🍅🥔 ENTRAÎNEMENT MODÈLE MALADIES FRUITS ET LÉGUMES")
print("="*60)

# Configuration ULTRA RAPIDE (10 époques mais rapide)
DATA_PATH = 'data/combined_dataset'
BATCH_SIZE = 128        # Plus grand = beaucoup plus rapide
EPOCHS = 10             # Toutes les époques
NUM_CLASSES = None      # Sera détecté automatiquement

# Vérifier que le dataset existe
if not os.path.exists(DATA_PATH):
    print(f"❌ Erreur: {DATA_PATH} n'existe pas")
    exit(1)

# Transformations ULTRA RAPIDES (64x64 au lieu de 96x96)
transform = transforms.Compose([
    transforms.Resize((64, 64)),     # 4x plus rapide
    transforms.ToTensor(),
    transforms.Normalize(mean=[0.485, 0.456, 0.406], std=[0.229, 0.224, 0.225])
])

# Charger le dataset
print("📂 Chargement du dataset combiné...")
full_dataset = datasets.ImageFolder(root=DATA_PATH, transform=transform)
print(f"✅ Dataset chargé : {len(full_dataset)} images")
print(f"📊 Classes trouvées : {full_dataset.classes}")
print(f"📈 Nombre de classes : {len(full_dataset.classes)}")

# Division train/validation (80% / 20%)
train_size = int(0.8 * len(full_dataset))
val_size = len(full_dataset) - train_size
train_dataset, val_dataset = random_split(full_dataset, [train_size, val_size])

train_loader = DataLoader(train_dataset, batch_size=BATCH_SIZE, shuffle=True, num_workers=0)
val_loader = DataLoader(val_dataset, batch_size=BATCH_SIZE, shuffle=False, num_workers=0)

print(f"🚂 Entraînement : {len(train_dataset)} images")
print(f"🔬 Validation : {len(val_dataset)} images")

# Modèle MobileNetV2 (léger et efficace)
print("\n🏗️ Création du modèle MobileNetV2...")
model = models.mobilenet_v2(pretrained=True)
model.classifier[1] = nn.Linear(model.last_channel, len(full_dataset.classes))

# GPU si disponible, sinon CPU
device = torch.device('cuda' if torch.cuda.is_available() else 'cpu')
model = model.to(device)

# Fonction de perte et optimiseur
criterion = nn.CrossEntropyLoss()
optimizer = torch.optim.Adam(model.parameters(), lr=0.001)

print(f"📱 Device: {device}")
print("\n🚀 Début de l'entraînement ULTRA RAPIDE...")
print("="*60)

# Boucle d'entraînement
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
    
    # Validation à la fin de chaque époque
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

# Sauvegarde du modèle
os.makedirs('output_final', exist_ok=True)
torch.save(model.state_dict(), 'output_final/final_model.pth')
print("✅ Modèle sauvegardé : output_final/final_model.pth")

# Sauvegarde des labels
with open('output_final/labels.txt', 'w') as f:
    for cls in full_dataset.classes:
        f.write(cls + '\n')
print("✅ Labels sauvegardés : output_final/labels.txt")

print("\n🎉 MODÈLE FINAL PRÊT !")
print("📁 Fichiers dans output_final/")
print(f"   - final_model.pth ({os.path.getsize('output_final/final_model.pth') / 1024 / 1024:.2f} MB)")
print("   - labels.txt")