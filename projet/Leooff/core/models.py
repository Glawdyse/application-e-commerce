from django.contrib.auth.models import AbstractUser
from django.db import models

from django.db import models
from django.contrib.auth.models import AbstractUser

class Utilisateur(AbstractUser):
    email = models.EmailField(unique=True)
    role = models.CharField(max_length=20, choices=[('user', 'User'), ('admin', 'Admin')], default='user')
    groups = models.ManyToManyField(
        'auth.Group',
        related_name='utilisateur_groups',
        blank=True,
    )
    user_permissions = models.ManyToManyField(
        'auth.Permission',
        related_name='utilisateur_permissions',
        blank=True,
    )

    def __str__(self):
        return self.username or "Utilisateur inconnu"

class Product(models.Model):
    name = models.CharField(max_length=255)
    price = models.DecimalField(max_digits=10, decimal_places=2)
    description = models.TextField()
    location = models.CharField(max_length=255)  # Champ pour la localisation
    image = models.ImageField(upload_to='products/', null=True, blank=True)
    image_url = models.URLField(null=True, blank=True)
    username = models.CharField(max_length=255)
    date_added = models.DateTimeField(auto_now_add=True)  # Champ automatique pour la date
    is_favorite = models.BooleanField(default=False)

    def __str__(self):
        return self.name



class Commande(models.Model):
    acheteur = models.ForeignKey(Utilisateur, on_delete=models.CASCADE, related_name='commandes')
    produit = models.ForeignKey(Product, on_delete=models.CASCADE)
    statut = models.CharField(max_length=20, default='en_attente')
    date_creation = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        acheteur_name = getattr(self.acheteur, 'username', 'Inconnu')
        produit_titre = getattr(self.produit, 'name', 'Sans titre')
        return f"Commande par {acheteur_name} pour {produit_titre}"

class Transaction(models.Model):
    commande = models.ForeignKey(Commande, on_delete=models.CASCADE)
    montant = models.DecimalField(max_digits=10, decimal_places=2)
    statut = models.CharField(max_length=20, default='en_cours')

    def __str__(self):
        produit_titre = getattr(self.commande.produit, 'name', 'Sans titre')
        return f"Transaction pour {produit_titre}"

class Livraison(models.Model):
    produit = models.ForeignKey(Product, on_delete=models.CASCADE)
    vendeur = models.ForeignKey(Utilisateur, on_delete=models.CASCADE, related_name='livraisons')
    methode_livraison = models.CharField(max_length=50, default='livreur')
    statut = models.CharField(max_length=20, default='en_attente')

    def __str__(self):
        vendeur_name = getattr(self.vendeur, 'username', 'Inconnu')
        produit_titre = getattr(self.produit, 'name', 'Sans titre')
        return f"Livraison de {produit_titre} par {vendeur_name}"

class Favorite(models.Model):
    product = models.ForeignKey(Product, on_delete=models.CASCADE)
    username = models.CharField(max_length=150)  # pas un ForeignKey vers User

    def __str__(self):
        return f"{self.username} ❤️ {self.product.name}"
    
class Order(models.Model):
    product = models.ForeignKey(Product, on_delete=models.CASCADE)
    buyer = models.ForeignKey(Utilisateur, related_name='buyer', on_delete=models.CASCADE)
    seller = models.ForeignKey(Utilisateur, related_name='seller', on_delete=models.CASCADE)
    status = models.CharField(max_length=50, default='pending')
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"Order {self.id} - {self.status}"

from django.db import models
from django.contrib.auth.models import User

from django.db import models
from django.utils import timezone

from django.db import models
from django.conf import settings

from django.db import models
from django.utils import timezone

class Notification(models.Model):
    STATUS_CHOICES = (
        ('pending', 'En attente'),
        ('accepted', 'Acceptée'),
        ('rejected', 'Rejetée'),
    )

    sender = models.CharField(max_length=150)  # Nom d'utilisateur de l'acheteur
    receiver = models.CharField(max_length=150)  # Nom d'utilisateur du vendeur
    message = models.TextField()
    related_product = models.IntegerField()  # ID du produit
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default='pending')
    created_at = models.DateTimeField(auto_now_add=True)
    
    def __str__(self):
        return f"Notification de {self.sender} à {self.receiver} pour le produit {self.related_product}"

from django.db import migrations, models

def set_default_receiver(apps, schema_editor):
    Notification = apps.get_model('core', 'Notification')
    Notification.objects.filter(receiver__isnull=True).update(receiver='unknown')


"""
from django.db import models

class UserLocation(models.Model):
    username = models.CharField(max_length=150, unique=True, db_index=True)  
    latitude = models.FloatField()
    longitude = models.FloatField()
    accuracy = models.FloatField(null=True, blank=True)
    address = models.CharField(max_length=255, blank=True)
    city = models.CharField(max_length=100, blank=True)
    country = models.CharField(max_length=100, blank=True)
    timestamp = models.DateTimeField(auto_now=True)
    is_shared = models.BooleanField(default=True)

    def __str__(self):
        return f"Location de {self.username} ({self.latitude}, {self.longitude})"
"""

from django.db import models

class UserLocation(models.Model):
    username = models.CharField(max_length=150)  # username reçu depuis Flutter
    latitude = models.FloatField(null=True, blank=True)
    longitude = models.FloatField(null=True, blank=True)
    updated_at = models.DateTimeField(auto_now=True)

    def __str__(self):
        return f"{self.username} - {self.latitude}, {self.longitude}"

