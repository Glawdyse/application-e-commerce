from django.contrib import admin
from django.urls import path, include
from core import views
from core.views import product_list
from core.views import login, signup, promote_to_admin
from core.views import admin_dashboard 
from core.views import sales_summary
from core.views import add_product
from core.views import get_username 
from core.views import get_category_statistics
from core.views import user_favorites
from core.views import ProductListView
from core.views import create_notification, update_notification
from core.views import get_user
from core.views import init_payment
from core.views import save_user_data

from rest_framework_simplejwt.views import (
    TokenObtainPairView,
    TokenRefreshView,
)
from django.conf import settings
from django.conf.urls.static import static

urlpatterns = [
    path('admin/', admin.site.urls),
    path('api/', include('core.urls')),
    path('api/login/', views.login, name='login'),# Ajoutez cette ligne pour le login
    path('api/signup/', views.signup, name='signup'),# Ajoutez cette ligne pour le signup
    path('api/token/', TokenObtainPairView.as_view(), name='token_obtain_pair'),
    path('api/token/refresh/', TokenRefreshView.as_view(), name='token_refresh'),
    path('api/promote-to-admin/', promote_to_admin, name='promote-to-admin'),
    path('api/admin/dashboard/', admin_dashboard, name='admin-dashboard'),
    path('api/sales-summary/', sales_summary, name='sales-summary'),
    path('api/categories/', get_category_statistics, name='category-statistics'),
    path('api/products/', add_product, name='add-product'),
    path('api/user/username/', get_username, name='get-username'),
    path('api/products/<int:product_id>/favorite/', views.update_product_favorite, name='product_favorite'),
    path('api/products/', views.get_favorite_products, name='get_favorite_products'),  # Utilisez un paramètre de requête pour filtrer
    path("api/favorites/<str:username>/", user_favorites),
    path('api/products/<str:username>/', ProductListView.as_view(), name='product-list'),
    path("api/products/", ProductListView.as_view(), name="product-list"),
    path('api/notifications', views.create_notification, name='create_notification'),
    path("api/get_user/<str:username>/", get_user, name="get_user"),
    path('api/notifications/<str:username>/', views.get_notifications, name='get_notifications'),
    path('api/notifications/<int:notif_id>', views.update_notification, name='update_notification'),
    path('api/all-notifications/', views.get_all_notifications, name='get_all_notifications'),
    path("api/payment/monetbil/", init_payment, name="init_payment"),
    path("api/save_user_data/", save_user_data, name="save_user_data"),
    #path('api/user/location/<str:username>/', views.get_locations, name='get_user_location'),
    #path('api/user/locations/all/', views.get_all_locations, name='get_all_locations'),
    #path("update-location/", views.update_location, name="update-location"),
] + static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)
