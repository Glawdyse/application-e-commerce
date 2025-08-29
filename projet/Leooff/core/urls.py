from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import (
    admin_dashboard,
    ProductViewSet,
    CommandeViewSet,
    TransactionViewSet,
    LivraisonViewSet,
    AdminUtilisateurViewSet,
    AdminProduitViewSet,
    AdminCommandeViewSet,
    AdminTransactionViewSet,
    AdminLivraisonViewSet,
    OrderViewSet
)

# Initialisation du routeur
router = DefaultRouter()

# Enregistrement des routes pour les vues d'administration
router.register(r'api/admin/utilisateurs', AdminUtilisateurViewSet, basename='admin-utilisateur')
router.register(r'api/admin/produits', AdminProduitViewSet, basename='admin-produit')
router.register(r'api/admin/commandes', AdminCommandeViewSet, basename='admin-commande')
router.register(r'api/admin/transactions', AdminTransactionViewSet, basename='admin-transaction')
router.register(r'api/admin/livraisons', AdminLivraisonViewSet, basename='admin-livraison')

# Enregistrement des routes pour les vues publiques
router.register(r'products', ProductViewSet, basename='product')
router.register(r'orders', OrderViewSet, basename='order')
router.register(r'commandes', CommandeViewSet, basename='commande')
router.register(r'transactions', TransactionViewSet, basename='transaction')
router.register(r'livraisons', LivraisonViewSet, basename='livraison')
urlpatterns = [
    path('', include(router.urls)),
    path('api/admin/dashboard/', admin_dashboard, name='admin-dashboard'),
]
