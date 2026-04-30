from flask import Flask, request, jsonify
from flask_cors import CORS
import torch
import torch.nn as nn
from torchvision import models, transforms
from PIL import Image
import io

app = Flask(__name__)
CORS(app)  # Important pour Flutter

# Configuration
NUM_CLASSES = 39
MODEL_PATH = 'output/plantai_model.pth'
LABELS_PATH = 'output/labels.txt'

print("📦 Chargement du modèle...")

# Charger les labels
with open(LABELS_PATH, 'r', encoding='utf-8') as f:
    labels = [line.strip() for line in f.readlines()]

# Créer le modèle
model = models.mobilenet_v2(pretrained=False)
model.classifier[1] = nn.Linear(model.last_channel, NUM_CLASSES)
model.load_state_dict(torch.load(MODEL_PATH, map_location='cpu'))
model.eval()

# Transformation des images
transform = transforms.Compose([
    transforms.Resize((128, 128)),
    transforms.ToTensor(),
    transforms.Normalize(mean=[0.485, 0.456, 0.406], std=[0.229, 0.224, 0.225])
])

print(f"✅ Modèle chargé ! {len(labels)} classes disponibles")

@app.route('/predict', methods=['POST'])
def predict():
    try:
        # Récupérer l'image
        if 'image' not in request.files:
            return jsonify({'success': False, 'error': 'Aucune image fournie'})
        
        file = request.files['image']
        image = Image.open(file.stream).convert('RGB')
        
        # Prédiction
        image_tensor = transform(image).unsqueeze(0)
        with torch.no_grad():
            outputs = model(image_tensor)
            probabilities = torch.nn.functional.softmax(outputs[0], dim=0)
            confidence, predicted = torch.max(probabilities, 0)
        
        # Nettoyer le nom de la maladie
        disease_name = labels[predicted.item()]
        disease_name = disease_name.replace('___', ' - ').replace('_', ' ')
        
        result = {
            'success': True,
            'disease': disease_name,
            'disease_code': labels[predicted.item()],
            'confidence': float(confidence.item()),
            'confidence_percent': round(float(confidence.item()) * 100, 2)
        }
        return jsonify(result)
    
    except Exception as e:
        return jsonify({'success': False, 'error': str(e)})

@app.route('/health', methods=['GET'])
def health():
    return jsonify({'status': 'ok', 'classes': len(labels), 'labels': labels[:5]})

@app.route('/classes', methods=['GET'])
def get_classes():
    return jsonify({'classes': labels})

if __name__ == '__main__':
    print("\n" + "="*50)
    print("🚀 SERVEUR PLANT DISEASE API")
    print("="*50)
    print(f"📊 {len(labels)} classes chargées")
    print(f"📍 http://localhost:5000")
    print(f"🔬 Endpoint: POST /predict")
    print(f"💚 Endpoint: GET /health")
    print("="*50)
    print("\n✅ Serveur prêt ! Appuyez sur Ctrl+C pour arrêter\n")
    app.run(host='0.0.0.0', port=5000, debug=False)