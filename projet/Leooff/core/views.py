from rest_framework import viewsets
from .models import Product, Commande, Transaction, Livraison
from .serializers import ProduitSerializer, CommandeSerializer, TransactionSerializer, LivraisonSerializer,LoginSerializer
from rest_framework.permissions import IsAuthenticated
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework import status
from core.models import Utilisateur
from django.contrib.auth import get_user_model


from rest_framework import viewsets, permissions, status
from rest_framework.decorators import action
from rest_framework.response import Response
from .models import Product, Favorite, Order
from .serializers import ProduitSerializer, FavoriteSerializer, OrderSerializer

class ProductViewSet(viewsets.ModelViewSet):
    queryset = Product.objects.all()
    serializer_class = ProduitSerializer
    permission_classes = [permissions.AllowAny]

    @action(detail=True, methods=['post'], permission_classes=[permissions.AllowAny])
    def favorite(self, request, pk=None):
        product = self.get_object()
        username = request.data.get("username")

        if not username:
            return Response({"error": "username is required"}, status=status.HTTP_400_BAD_REQUEST)

        favorite, created = Favorite.objects.get_or_create(
            username=username,
            product=product
        )

        if not created:
            # si déjà favori, on supprime (toggle)
            favorite.delete()
            return Response({'status': 'unfavorited'}, status=200)

        return Response({'status': 'favorited'}, status=201)

        
        serializer = self.get_serializer(product)
        return Response(serializer.data)
        if not username:
            return Response({"error": "username is required"}, status=400)


from rest_framework.views import APIView
from rest_framework.response import Response
from .models import Product
from .serializers import ProduitSerializer

class ProductListView(APIView):
    def get(self, request, username=None, *args, **kwargs):
        if username:
            products = Product.objects.filter(user__username=username)
        else:
            products = Product.objects.all()

        serializer = ProduitSerializer(products, many=True)
        return Response(serializer.data, status=status.HTTP_200_OK)


    
    def list(self, request, *args, **kwargs):
        username = request.query_params.get('username', None)
        if username:
            queryset = Product.objects.filter(username=username)
        else:
            queryset = Product.objects.all()
        serializer = self.get_serializer(queryset, many=True)
        return Response(serializer.data)

    def perform_create(self, serializer):
        serializer.save(username=self.request.user.username)


class OrderViewSet(viewsets.ModelViewSet):
    queryset = Order.objects.all()
    serializer_class = OrderSerializer
    permission_classes = [permissions.IsAuthenticated]

    def perform_create(self, serializer):
        product = serializer.validated_data['product']
        serializer.save(buyer=self.request.user, seller=product.owner)

    @action(detail=True, methods=['post'])
    def validate(self, request, pk=None):
        order = self.get_object()
        if order.seller != request.user:
            return Response({'error': 'Permission denied.'}, status=status.HTTP_403_FORBIDDEN)
        order.status = 'validated'
        order.save()
        return Response({'status': 'order validated'})


class CommandeViewSet(viewsets.ModelViewSet):
    queryset = Commande.objects.all()
    serializer_class = CommandeSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        if self.request.user.role in ['acheteur', 'les_deux']:
            return Commande.objects.filter(acheteur=self.request.user)
        return Commande.objects.none()

class TransactionViewSet(viewsets.ModelViewSet):
    queryset = Transaction.objects.all()
    serializer_class = TransactionSerializer
    permission_classes = [IsAuthenticated]

class LivraisonViewSet(viewsets.ModelViewSet):
    queryset = Livraison.objects.all()
    serializer_class = LivraisonSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        if self.request.user.role in ['vendeur', 'les_deux']:
            return Livraison.objects.filter(vendeur=self.request.user)
        return Livraison.objects.none()
    # monapp/views.py

from rest_framework.decorators import api_view, permission_classes
from rest_framework.response import Response
from rest_framework import status
from django.contrib.auth import authenticate, get_user_model
from rest_framework_simplejwt.tokens import RefreshToken

@api_view(['POST'])
@permission_classes([AllowAny])
def login(request):
    print("Données reçues :", request.data)  # Débogage
    serializer = LoginSerializer(data=request.data)
    if not serializer.is_valid():
        print("Erreur de validation :", serializer.errors)  # Débogage
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

    User = get_user_model()
    email = serializer.validated_data['email']
    password = serializer.validated_data['password']

    print(f"Tentative d'authentification avec email : {email}")  # Débogage
    user = authenticate(request, username=email, password=password)
    if user is not None:
        print(f"Utilisateur authentifié : {user.username}")  # Débogage
        try:
            refresh = RefreshToken.for_user(user)
            print("Tokens générés :", {
                'refresh': str(refresh),
                'access': str(refresh.access_token),
            })  # Débogage
            return Response({
                'message': 'Login successful',
                'role': user.role,
                'refresh': str(refresh),
                'access': str(refresh.access_token),
                'username': user.username,
            }, status=status.HTTP_200_OK)
        except Exception as e:
            print(f"Erreur lors de la génération des tokens : {e}")  # Débogage
            return Response({'error': f'Token generation failed: {str(e)}'}, status=status.HTTP_500_INTERNAL_SERVER_ERROR)
    else:
        print("Échec de l'authentification : identifiants invalides")  # Débogage
        return Response({'error': 'Invalid credentials'}, status=status.HTTP_401_UNAUTHORIZED)
    
# core/views.py
from rest_framework.decorators import api_view, permission_classes
from rest_framework.response import Response
from rest_framework import status
from django.contrib.auth import get_user_model
from django.contrib.auth.hashers import make_password

from rest_framework.decorators import api_view, permission_classes
from rest_framework.response import Response
from rest_framework import status
from .serializers import SignupSerializer

@api_view(['POST'])
@permission_classes([AllowAny])
def signup(request):
    print("Données reçues :", request.data)  # Débogage
    serializer = SignupSerializer(data=request.data)
    if serializer.is_valid():
        serializer.save()
        return Response({'message': 'User created successfully'}, status=status.HTTP_201_CREATED)
    return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAdminUser
from rest_framework.response import Response
from rest_framework import status
from django.contrib.auth import get_user_model

@api_view(['POST'])
@permission_classes([IsAdminUser])
def promote_to_admin(request):
    email = request.data.get('email')
    if not email:
        return Response({'error': 'Email is required'}, status=status.HTTP_400_BAD_REQUEST)

    User = get_user_model()
    try:
        user = User.objects.get(email=email)
        user.role = 'admin'
        user.save()
        return Response({'message': f'User {user.email} has been promoted to admin.'}, status=status.HTTP_200_OK)
    except User.DoesNotExist:
        return Response({'error': 'User not found.'}, status=status.HTTP_404_NOT_FOUND)

# core/views.py
from rest_framework import viewsets
from rest_framework.permissions import IsAdminUser
from .models import Utilisateur, Product, Commande, Transaction, Livraison
from .serializers import UtilisateurSerializer, ProduitSerializer, CommandeSerializer, TransactionSerializer, LivraisonSerializer

class AdminUtilisateurViewSet(viewsets.ModelViewSet):
    queryset = Utilisateur.objects.all()
    serializer_class = UtilisateurSerializer
    permission_classes = [IsAdminUser]

class AdminProduitViewSet(viewsets.ModelViewSet):
    queryset = Product.objects.all()
    serializer_class = ProduitSerializer
    permission_classes = [IsAdminUser]

class AdminCommandeViewSet(viewsets.ModelViewSet):
    queryset = Commande.objects.all()
    serializer_class = CommandeSerializer
    permission_classes = [IsAdminUser]

class AdminTransactionViewSet(viewsets.ModelViewSet):
    queryset = Transaction.objects.all()
    serializer_class = TransactionSerializer
    permission_classes = [IsAdminUser]

class AdminLivraisonViewSet(viewsets.ModelViewSet):
    queryset = Livraison.objects.all()
    serializer_class = LivraisonSerializer
    permission_classes = [IsAdminUser]


from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import IsAdminUser
from rest_framework.response import Response
from django.db.models import Count
from .models import Utilisateur, Product, Commande, Transaction, Livraison

@api_view(['GET'])
@permission_classes([IsAdminUser])
def admin_dashboard(request):
    # Statistiques sur les utilisateurs
    total_utilisateurs = Utilisateur.objects.count()
    total_admins = Utilisateur.objects.filter(role='admin').count()

    # Statistiques sur les produits
    total_produits = Produit.objects.count()

    # Statistiques sur les commandes
    total_commandes = Commande.objects.count()
    commandes_en_attente = Commande.objects.filter(statut='en_attente').count()

    # Statistiques sur les transactions
    total_transactions = Transaction.objects.count()
    transactions_en_cours = Transaction.objects.filter(statut='en_cours').count()

    # Statistiques sur les livraisons
    total_livraisons = Livraison.objects.count()
    livraisons_en_attente = Livraison.objects.filter(statut='en_attente').count()

    # Préparation des données pour la réponse
    data = {
        'message': 'Bienvenue sur le tableau de bord de l\'administrateur',
        'statistiques': {
            'utilisateurs': {
                'total': total_utilisateurs,
                'admins': total_admins,
            },
            'produits': {
                'total': total_produits,
            },
            'commandes': {
                'total': total_commandes,
                'en_attente': commandes_en_attente,
            },
            'transactions': {
                'total': total_transactions,
                'en_cours': transactions_en_cours,
            },
            'livraisons': {
                'total': total_livraisons,
                'en_attente': livraisons_en_attente,
            },
        },
    }
    return Response(data)

from rest_framework.decorators import api_view
from rest_framework.response import Response
from .models import Order

@api_view(['GET'])
def sales_summary(request):
    sold_orders = Order.objects.filter(status='validated')
    total_sales = sum(order.product.price for order in sold_orders)
    return Response({'total_sales': total_sales})

from rest_framework.decorators import api_view
from rest_framework.response import Response
from .models import Transaction
from .serializers import TransactionSerializer

@api_view(['GET'])
def get_transactions(request):
    transactions = Transaction.objects.all().order_by('-date')  # Récupérer toutes les transactions, triées par date décroissante
    serializer = TransactionSerializer(transactions, many=True)
    return Response(serializer.data)

from rest_framework.decorators import api_view
from rest_framework.response import Response
from django.db.models import Count
from .models import Product

@api_view(['GET'])
def get_category_statistics(request):
    # Récupérer les catégories les plus utilisées
    category_stats = Product.objects.values('category').annotate(
        count=Count('category')
    ).order_by('-count')[:3]  # Récupérer les 3 catégories les plus utilisées

    # Calculer le pourcentage de chaque catégorie
    total_products = sum(category['count'] for category in category_stats)
    for category in category_stats:
        category['percentage'] = (category['count'] / total_products) * 100

    # Retourner les statistiques des catégories
    return Response(category_stats)

from rest_framework.decorators import api_view
from rest_framework.response import Response
from rest_framework import status
from .models import Product
from .serializers import ProduitSerializer

@api_view(['POST'])
@permission_classes([AllowAny])
def add_product(request):
    print("Received data:", request.data)
    data = request.data.copy()
    data['username'] = request.user.username
    print("Processed data:", data)
    print("Données reçues pour l'ajout de produit :", request.data)  # Débogage
    serializer = ProduitSerializer(data=request.data)
    if serializer.is_valid():
        serializer.save()
        return Response(serializer.data, status=status.HTTP_201_CREATED)
    return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


from rest_framework.decorators import api_view
from rest_framework.response import Response
from rest_framework import status
from .models import Product

@api_view(['GET', 'POST'])
@permission_classes([AllowAny])
def product_list(request):
    if request.method == 'GET':
        products = Product.objects.all()
        serializer = ProduitSerializer(products, many=True)
        return Response(serializer.data)

    elif request.method == 'POST':
        serializer = ProduitSerializer(data=request.data)
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

from rest_framework.decorators import api_view, permission_classes
from rest_framework.response import Response
from rest_framework import status
from django.contrib.auth import get_user_model

User = get_user_model()

@api_view(['GET'])
@permission_classes([AllowAny])
def get_username(request):
    email = request.GET.get('email')
    if email:
        try:
            user = User.objects.get(email=email)
            return Response({'username': user.username}, status=status.HTTP_200_OK)
        except User.DoesNotExist:
            return Response({'error': 'User not found'}, status=status.HTTP_404_NOT_FOUND)
    return Response({'error': 'Email parameter is required'}, status=status.HTTP_400_BAD_REQUEST)

from rest_framework.decorators import api_view
from rest_framework.response import Response
from rest_framework import status
from django.shortcuts import get_object_or_404
from django.http import JsonResponse

def get_user(request, username):
    try:
        user = User.objects.get(username=username)
        return JsonResponse({"id": user.id, "username": user.username, "email": user.email})
    except User.DoesNotExist:
        return JsonResponse({"error": "User not found"}, status=404)

from rest_framework import status
from .models import Product, Favorite

@api_view(['POST'])
@permission_classes([AllowAny])
def update_product_favorite(request, product_id):
    username = request.data.get("username")  # envoyé par Flutter
    try:
        product = Product.objects.get(id=product_id)
    except Product.DoesNotExist:
        return Response({"error": "Produit introuvable"}, status=status.HTTP_404_NOT_FOUND)

    favorite, created = Favorite.objects.get_or_create(product=product, username=username)

    if not created:  
        favorite.delete()
        return Response({"message": "Retiré des favoris"}, status=status.HTTP_200_OK)

    return Response({"message": "Ajouté aux favoris"}, status=status.HTTP_201_CREATED)


@api_view(['GET'])
@permission_classes([AllowAny])
def get_favorite_products(request):
    username = request.query_params.get('username')
    if not username:
        return Response({"error": "Username is required"}, status=status.HTTP_400_BAD_REQUEST)

    serializer = ProduitSerializer(products, many=True)
    return Response(serializer.data, status=status.HTTP_200_OK)

# views.py
from rest_framework.decorators import api_view
from rest_framework.response import Response
from .models import Favorite

@api_view(['GET'])
@permission_classes([AllowAny])
def user_favorites(request, username):
    favorites = Favorite.objects.filter(username=username).select_related('product')
    products = [fav.product for fav in favorites]
    serializer = ProduitSerializer(products, many=True, context={'request': request})
    return Response(serializer.data)

# views.py
from rest_framework import generics, filters
from .models import Product
from .serializers import ProduitSerializer
from .models import Product, Notification
from .serializers import NotificationSerializer
from django.utils import timezone
from datetime import timedelta

class ProductListView(generics.ListAPIView):
    queryset = Product.objects.all()
    serializer_class = ProduitSerializer
    filter_backends = [filters.SearchFilter]
    search_fields = ['name', 'description', 'category__name']
    permission_classes = [permissions.AllowAny]

from .serializers import ProduitSerializer, UserSerializer, NotificationSerializer
from django.utils import timezone
from datetime import timedelta
from .models import Notification



@api_view(['POST'])
@permission_classes([AllowAny])
def register_user(request):
    serializer = UserSerializer(data=request.data)
    if serializer.is_valid():
        if not request.data.get('age'):
            return Response({"error": "L'âge est requis."}, status=status.HTTP_400_BAD_REQUEST)
        serializer.save()
        return Response(serializer.data, status=status.HTTP_201_CREATED)
    return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


from rest_framework import viewsets
from .models import Notification
from .serializers import NotificationSerializer

class NotificationViewSet(viewsets.ModelViewSet):
    queryset = Notification.objects.all()
    serializer_class = NotificationSerializer


@api_view(['POST'])
@permission_classes([AllowAny])
def create_notification(request):
    print("Received notification data:", request.data)
    
    # Limite de notifications par utilisateur (10 par jour pour prévenir les fraudes)
    one_day_ago = timezone.now() - timedelta(days=1)
    notification_count = Notification.objects.filter(
        sender=request.data.get('sender'),
        created_at__gte=one_day_ago
    ).count()
    """if notification_count >= 10:
        print("⚠ Tentative de spam détectée pour l'utilisateur:", request.data.get('sender'))
        return Response(
            {"error": "Limite de notifications quotidiennes atteinte."},
            status=status.HTTP_429_TOO_MANY_REQUESTS
        )"""
    
    serializer = NotificationSerializer(data=request.data)
    if serializer.is_valid():
        serializer.save()
        return Response(serializer.data, status=status.HTTP_201_CREATED)
    print("Notification serializer errors:", serializer.errors)
    return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

@api_view(['GET'])
@permission_classes([AllowAny])
def get_notifications(request, username):
    notifications = Notification.objects.filter(receiver=username)
    serializer = NotificationSerializer(notifications, many=True)
    return Response(serializer.data)

@api_view(['GET'])
@permission_classes([AllowAny])
def get_all_notifications(request):
    notifications = Notification.objects.all()
    serializer = NotificationSerializer(notifications, many=True)
    return Response(serializer.data)


@api_view(['POST'])
@permission_classes([AllowAny])
def update_notification(request, notif_id):
    try:
       notification = Notification.objects.get(id=notif_id)
    except Notification.DoesNotExist:
        return Response({"error": "Notification non trouvée."}, status=status.HTTP_404_NOT_FOUND)
       
    serializer = NotificationSerializer(notification, data=request.data, partial=True)
    if serializer.is_valid():
       serializer.save()
       return Response(serializer.data)
    return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

# core/views.py
from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt
import json

import json
from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt

@csrf_exempt
def init_payment(request):
    if request.method == "POST":
        try:
            body = json.loads(request.body.decode("utf-8"))
            amount = body.get("amount")
            phone = body.get("phone")
            user = body.get("user", "anonymous")

            if not amount or not phone:
                return JsonResponse({"success": False, "error": "amount et phone sont obligatoires"}, status=400)

            service_key = "EJoIkZ6BUj2LrebrabRTPJV9ofwBc97J"  # ✅ ta clé Monetbil
            url = f"https://api.monetbil.com/widget/v2.1/{service_key}"

            payload = {
                "amount": amount,
                "phone": phone,
                "phone_lock": "1",   # ✅ Monetbil attend "1"/"0" et pas True/False
                "locale": "fr",
                "currency": "XAF",
                "item_ref": "PROD123",
                "payment_ref": "CMD456",
                "user": user,
                "return_url": "http://127.0.0.1:8000/payment/success",
                "notify_url": "http://127.0.0.1:8000/payment/notify",
                "logo": "http://127.0.0.1:8000/static/logo.png"
            }

            response = requests.post(url, data=payload, timeout=10)

            try:
                data = response.json()
            except ValueError:
                return JsonResponse({"success": False, "error": "Réponse Monetbil invalide", "raw": response.text}, status=500)

            if "payment_url" in data:
                return JsonResponse({"success": True, "payment_url": data["payment_url"]})
            else:
                return JsonResponse({"success": False, "error": "payment_url manquant", "data": data}, status=400)

        except Exception as e:
            return JsonResponse({"success": False, "error": str(e)}, status=500)

    return JsonResponse({"error": "Méthode non autorisée"}, status=405)


from rest_framework.decorators import api_view
from rest_framework.response import Response
from rest_framework import status
from .serializers import UserLocationSerializer

@api_view(["POST"])
def save_user_data(request):
    serializer = UserLocationSerializer(data=request.data)
    if serializer.is_valid():
        location = serializer.save()
        return Response({
            "message": "✅ Données sauvegardées",
            "username": location.username,
            "latitude": location.latitude,
            "longitude": location.longitude,
        }, status=status.HTTP_200_OK)
    return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)
