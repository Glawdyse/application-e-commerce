from rest_framework import serializers
from django.contrib.auth import get_user_model
from .models import Utilisateur, Product, Commande, Transaction, Livraison, Favorite, Order
from .models import Notification

User = get_user_model()

class UtilisateurSerializer(serializers.ModelSerializer):
    class Meta:
        model = Utilisateur
        fields = ['id', 'username', 'email', 'role']


class ProduitSerializer(serializers.ModelSerializer):
    image_url = serializers.SerializerMethodField()
    class Meta:
        model = Product
        fields = '__all__'

    def get_image_url(self, obj):
        request = self.context.get('request')
        if obj.image:  # si le produit a une image
            return request.build_absolute_uri(obj.image.url)

class FavoriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = Favorite
        fields = '__all__'

class OrderSerializer(serializers.ModelSerializer):
    class Meta:
        model = Order
        fields = '__all__'

class CommandeSerializer(serializers.ModelSerializer):
    class Meta:
        model = Commande
        fields = ['id', 'acheteur', 'produit', 'statut', 'date_creation']

class TransactionSerializer(serializers.ModelSerializer):
    class Meta:
        model = Transaction
        fields = ['id', 'commande', 'montant', 'statut']

class LivraisonSerializer(serializers.ModelSerializer):
    class Meta:
        model = Livraison
        fields = ['id', 'produit', 'vendeur', 'methode_livraison', 'statut']

class SignupSerializer(serializers.ModelSerializer):
    class Meta:
        model = User
        fields = ['username', 'email', 'password']
        extra_kwargs = {
            'password': {'write_only': True},
            'username': {'required': True},
            'email': {'required': True}
        }

    def validate_username(self, value):
        if not value:
            raise serializers.ValidationError("Username is required")
        return value

    def validate_email(self, value):
        if not value:
            raise serializers.ValidationError("Email is required")
        return value

    def create(self, validated_data):
        user = User.objects.create_user(
            username=validated_data['username'],
            email=validated_data['email'],
            password=validated_data['password']
        )
        return user

class LoginSerializer(serializers.Serializer):
    email = serializers.EmailField(required=True)
    password = serializers.CharField(required=True, write_only=True)

from rest_framework import serializers
from .models import Notification
from rest_framework import serializers
from django.contrib.auth import get_user_model
from .models import Product, Notification

User = get_user_model()

class UserSerializer(serializers.ModelSerializer):
    class Meta:
        model = User
        fields = ['username', 'email', 'age']


class NotificationSerializer(serializers.ModelSerializer):
    class Meta:
        model = Notification
        fields = ['id', 'sender', 'receiver', 'message', 'related_product', 'status', 'created_at']

    def validate(self, data):
        
        return data

from rest_framework import serializers
from .models import UserLocation

class UserLocationSerializer(serializers.ModelSerializer):
    class Meta:
        model = UserLocation
        fields = ["username", "latitude", "longitude"]

    def create(self, validated_data):
        # Mettre à jour si username existe déjà
        obj, _ = UserLocation.objects.update_or_create(
            username=validated_data["username"],
            defaults={
                "latitude": validated_data["latitude"],
                "longitude": validated_data["longitude"],
            }
        )
        return obj
