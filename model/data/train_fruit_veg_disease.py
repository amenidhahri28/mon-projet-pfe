import os
import torch
import torch.nn as nn
from torchvision import datasets, transforms, models
from torch.utils.data import DataLoader, Subset

print("="*60)
print("🍅🥔 MODÈLE MALADIES FRUITS ET LÉGUMES")
print("="*60)

# Chemin du dataset PlantDoc
DATA_PATH = 'data/PlantDoc-Dataset'

if not os.path.exists(DATA_PATH):
    print(f"❌ Erreur: {DATA_PATH} n'existe pas")
    print("   git clone https://github.com/pratikkayal/PlantDoc-Dataset.git")
    exit(1)

# Transformations
transform = transforms.Compose([
    transforms.Resize((128, 128)),
    transforms.ToTensor(),
    transforms.Normalize(mean=[0.485, 0.456, 0.406], std=[0.229, 0.224, 0.225])
])

print("📂 Chargement du dataset...")
full_dataset = datasets.ImageFolder(root=DATA_PATH, transform=transform)
NUM_CLASSES = len(full_dataset.classes)

print(f"✅ Dataset chargé : {len(full_dataset)} images")
print(f"   Classes : {NUM_CLASSES}")
print(f"   Labels : {full_dataset.classes}")

# Division
train_size = int(0.8 * len(full_dataset))
val_size = len(full_dataset) - train_size
train_dataset, val_dataset = torch.utils.data.random_split(full_dataset, [train_size, val_size])

train_loader = DataLoader(train_dataset, batch_size=32, shuffle=True)
val_loader = DataLoader(val_dataset, batch_size=32, shuffle=False)

print(f"   Train : {len(train_dataset)} images")
print(f"   Validation : {len(val_dataset)} images")

# Modèle
print("\n🏗️ Création du modèle...")
model = models.mobilenet_v2(pretrained=True)
model.classifier[1] = nn.Linear(model.last_channel, NUM_CLASSES)

device = torch.device('cpu')
model = model.to(device)

criterion = nn.CrossEntropyLoss()
optimizer = torch.optim.Adam(model.parameters(), lr=0.001)

print(f"📱 Device: {device}")
print("\n🚀 Entraînement...")
print("="*60)

EPOCHS = 20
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

# Sauvegarde
os.makedirs('output_fruit_veg', exist_ok=True)
torch.save(model.state_dict(), 'output_fruit_veg/fruit_veg_disease_model.pth')
print("✅ Modèle sauvegardé : output_fruit_veg/fruit_veg_disease_model.pth")

with open('output_fruit_veg/fruit_veg_labels.txt', 'w') as f:
    for cls in full_dataset.classes:
        f.write(cls + '\n')
print("✅ Labels sauvegardés : output_fruit_veg/fruit_veg_labels.txt")

print("\n🎉 MODÈLE MALADIES FRUITS/LÉGUMES PRÊT !")