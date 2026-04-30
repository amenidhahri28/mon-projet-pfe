import torch
import torch.nn as nn
from torchvision import datasets, transforms, models
from torch.utils.data import DataLoader, Subset

print("⚡ FINE-TUNING ULTRA RAPIDE (10 min) ⚡")

DATA_PATH = 'data/combined_dataset'
BATCH_SIZE = 128
EPOCHS = 3
IMAGE_SIZE = 32

transform = transforms.Compose([
    transforms.Resize((IMAGE_SIZE, IMAGE_SIZE)),
    transforms.ToTensor(),
    transforms.Normalize(mean=[0.485, 0.456, 0.406], std=[0.229, 0.224, 0.225])
])

print("📂 Chargement du dataset...")
full_dataset = datasets.ImageFolder(root=DATA_PATH, transform=transform)
NUM_CLASSES = len(full_dataset.classes)
print(f"✅ {len(full_dataset)} images, {NUM_CLASSES} classes")

# Utiliser 50% des images
subset_size = int(0.5 * len(full_dataset))
full_dataset = Subset(full_dataset, range(subset_size))

train_size = int(0.8 * len(full_dataset))
val_size = len(full_dataset) - train_size
train_dataset, val_dataset = torch.utils.data.random_split(full_dataset, [train_size, val_size])

train_loader = DataLoader(train_dataset, batch_size=BATCH_SIZE, shuffle=True)
val_loader = DataLoader(val_dataset, batch_size=BATCH_SIZE, shuffle=False)

print("📦 Création du modèle...")
model = models.mobilenet_v2(pretrained=True)  # Utiliser pretrained=True pour les poids ImageNet
model.classifier[1] = nn.Linear(model.last_channel, NUM_CLASSES)

# 🔥 Charger les poids de l'ancien modèle pour les classes communes
print("📦 Transfert des poids de l'ancien modèle...")
try:
    old_state_dict = torch.load('output_final/final_model.pth', map_location='cpu')
    
    # Ne charger que les poids qui correspondent
    new_state_dict = model.state_dict()
    for name, param in old_state_dict.items():
        if name in new_state_dict and param.shape == new_state_dict[name].shape:
            new_state_dict[name] = param
            print(f"   ✅ {name} transféré")
        else:
            print(f"   ⚠️ {name} ignoré (shape mismatch)")
    
    model.load_state_dict(new_state_dict, strict=False)
    print("✅ Poids transférés avec succès")
except Exception as e:
    print(f"⚠️ Transfert partiel: {e}")

device = torch.device('cpu')
model = model.to(device)

# Fine-tuning : dégeler toutes les couches pour un meilleur apprentissage
for param in model.parameters():
    param.requires_grad = True

criterion = nn.CrossEntropyLoss()
optimizer = torch.optim.Adam(model.parameters(), lr=0.0005)  # LR plus faible pour fine-tuning

print("\n🚀 Fine-tuning ultra rapide...")
print("="*40)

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
    print(f"Epoch [{epoch+1}/{EPOCHS}] - Loss: {running_loss/len(train_loader):.4f} - Acc: {accuracy:.2f}%")

torch.save(model.state_dict(), 'output_final/final_model_updated.pth')
print("\n✅ Modèle mis à jour sauvegardé : output_final/final_model_updated.pth")