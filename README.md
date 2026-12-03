
{
ousa@example.com
ousa11223344
}







asdfasdf





sss


my_flutter_app/
│
├── .github/
│   └── workflows/
│       ├── flutter_analyze.yml
│       ├── flutter_test.yml
│       └── flutter_build.yml
│
├── .vscode/
│   ├── launch.json
│   └── settings.json
│
├── android/
├── ios/
├── linux/
├── macos/
├── web/
├── windows/
│
├── assets/
│   ├── fonts/
│   │   ├── poppins/
│   │   └── battambang/
│   │
│   ├── icons/
│   │   ├── app_icons/
│   │   └── payment_icons/
│   │
│   ├── images/
│   │   ├── logo/
│   │   ├── onboarding/
│   │   ├── banners/
│   │   ├── products/
│   │   ├── categories/
│   │   ├── placeholders/
│   │   └── illustrations/
│   │
│   ├── animations/
│   │   ├── loading/
│   │   ├── success/
│   │   └── empty_states/
│   │
│   └── translations/
│       ├── en_US.json
│       └── km_KH.json
│
├── lib/
│   │
│   ├── main.dart
│   │
│   ├── app/
│   │   ├── app.dart
│   │   ├── app_binding.dart
│   │   ├── app_initializer.dart
│   │   │
│   │   ├── config/
│   │   │   ├── app_config.dart
│   │   │   ├── environment.dart
│   │   │   ├── flavor_config.dart
│   │   │   └── build_config.dart
│   │   │
│   │   ├── routes/
│   │   │   ├── app_pages.dart
│   │   │   ├── app_routes.dart
│   │   │   └── route_names.dart
│   │   │
│   │   ├── bindings/
│   │   │   ├── initial_binding.dart
│   │   │   ├── global_binding.dart
│   │   │   └── shared_binding.dart
│   │   │
│   │   └── middleware/
│   │       ├── auth_middleware.dart
│   │       ├── guest_middleware.dart
│   │       ├── role_middleware.dart
│   │       └── onboarding_middleware.dart
│   │
│   ├── core/
│   │   ├── constants/
│   │   │   ├── api_constants.dart
│   │   │   ├── app_constants.dart
│   │   │   ├── app_keys.dart
│   │   │   ├── asset_constants.dart
│   │   │   ├── storage_keys.dart
│   │   │   └── pagination_constants.dart
│   │   │
│   │   ├── network/
│   │   │   ├── api_client.dart
│   │   │   ├── dio_client.dart
│   │   │   ├── api_endpoints.dart
│   │   │   ├── api_interceptors.dart
│   │   │   ├── auth_interceptor.dart
│   │   │   ├── error_interceptor.dart
│   │   │   ├── network_info.dart
│   │   │   ├── api_response.dart
│   │   │   ├── api_request.dart
│   │   │   └── multipart_service.dart
│   │   │
│   │   ├── errors/
│   │   │   ├── app_exception.dart
│   │   │   ├── api_exception.dart
│   │   │   ├── failure.dart
│   │   │   └── error_handler.dart
│   │   │
│   │   ├── storage/
│   │   │   ├── secure_storage_service.dart
│   │   │   ├── local_storage_service.dart
│   │   │   ├── cache_service.dart
│   │   │   └── database_service.dart
│   │   │
│   │   ├── services/
│   │   │   ├── connectivity_service.dart
│   │   │   ├── notification_service.dart
│   │   │   ├── permission_service.dart
│   │   │   ├── logger_service.dart
│   │   │   ├── device_service.dart
│   │   │   └── file_service.dart
│   │   │
│   │   ├── theme/
│   │   │   ├── app_theme.dart
│   │   │   ├── app_colors.dart
│   │   │   ├── app_text_styles.dart
│   │   │   ├── app_dimensions.dart
│   │   │   ├── light_theme.dart
│   │   │   └── dark_theme.dart
│   │   │
│   │   ├── localization/
│   │   │   ├── app_translations.dart
│   │   │   ├── translation_service.dart
│   │   │   ├── locale_keys.dart
│   │   │   └── locale_config.dart
│   │   │
│   │   ├── responsive/
│   │   │   ├── app_breakpoints.dart
│   │   │   ├── responsive_builder.dart
│   │   │   ├── responsive_helper.dart
│   │   │   ├── responsive_layout.dart
│   │   │   └── responsive_grid.dart
│   │   │
│   │   ├── validators/
│   │   │   ├── email_validator.dart
│   │   │   ├── password_validator.dart
│   │   │   ├── phone_validator.dart
│   │   │   └── form_validator.dart
│   │   │
│   │   ├── utils/
│   │   │   ├── date_utils.dart
│   │   │   ├── currency_utils.dart
│   │   │   ├── formatting_utils.dart
│   │   │   ├── device_utils.dart
│   │   │   ├── image_utils.dart
│   │   │   └── debounce_utils.dart
│   │   │
│   │   └── widgets/
│   │       ├── app_button.dart
│   │       ├── app_text_field.dart
│   │       ├── app_loader.dart
│   │       ├── app_error_widget.dart
│   │       ├── app_empty_widget.dart
│   │       ├── app_network_image.dart
│   │       ├── app_dialog.dart
│   │       ├── app_shimmer.dart
│   │       └── app_pagination_loader.dart
│   │
│   ├── data/
│   │   └── shared/
│   │       ├── models/
│   │       │   ├── pagination_model.dart
│   │       │   └── api_error_model.dart
│   │       └── mappers/
│   │           └── response_mapper.dart
│   │
│   ├── features/
│   │   │
│   │   ├── splash/
│   │   │   └── presentation/
│   │   │       ├── bindings/
│   │   │       │   └── splash_binding.dart
│   │   │       ├── controllers/
│   │   │       │   └── splash_controller.dart
│   │   │       ├── screens/
│   │   │       │   └── splash_screen.dart
│   │   │       └── widgets/
│   │   │           └── splash_logo.dart
│   │   │
│   │   ├── onboarding/
│   │   │   ├── data/
│   │   │   │   └── models/
│   │   │   │       └── onboarding_model.dart
│   │   │   └── presentation/
│   │   │       ├── bindings/
│   │   │       │   └── onboarding_binding.dart
│   │   │       ├── controllers/
│   │   │       │   └── onboarding_controller.dart
│   │   │       ├── screens/
│   │   │       │   └── onboarding_screen.dart
│   │   │       └── widgets/
│   │   │           ├── onboarding_item.dart
│   │   │           └── page_indicator.dart
│   │   │
│   │   ├── auth/
│   │   │   ├── data/
│   │   │   │   ├── datasources/
│   │   │   │   │   └── auth_remote_datasource.dart
│   │   │   │   ├── models/
│   │   │   │   │   ├── login_request_model.dart
│   │   │   │   │   ├── signup_request_model.dart
│   │   │   │   │   └── auth_response_model.dart
│   │   │   │   └── repositories/
│   │   │   │       └── auth_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   │   └── user_entity.dart
│   │   │   │   ├── repositories/
│   │   │   │   │   └── auth_repository.dart
│   │   │   │   └── usecases/
│   │   │   │       ├── login_usecase.dart
│   │   │   │       ├── signup_usecase.dart
│   │   │   │       ├── logout_usecase.dart
│   │   │   │       ├── refresh_token_usecase.dart
│   │   │   │       └── get_current_user_usecase.dart
│   │   │   └── presentation/
│   │   │       ├── bindings/
│   │   │       │   └── auth_binding.dart
│   │   │       ├── controllers/
│   │   │       │   ├── auth_controller.dart
│   │   │       │   ├── login_controller.dart
│   │   │       │   └── signup_controller.dart
│   │   │       ├── screens/
│   │   │       │   ├── login_screen.dart
│   │   │       │   ├── signup_screen.dart
│   │   │       │   ├── forgot_password_screen.dart
│   │   │       │   └── reset_password_screen.dart
│   │   │       └── widgets/
│   │   │           ├── login_form.dart
│   │   │           ├── signup_form.dart
│   │   │           ├── social_login_button.dart
│   │   │           └── password_field.dart
│   │   │
│   │   ├── home/
│   │   │   ├── data/
│   │   │   │   ├── datasources/
│   │   │   │   │   └── home_remote_datasource.dart
│   │   │   │   ├── models/
│   │   │   │   │   ├── home_banner_model.dart
│   │   │   │   │   ├── home_section_model.dart
│   │   │   │   │   └── home_response_model.dart
│   │   │   │   └── repositories/
│   │   │   │       └── home_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   │   ├── home_banner_entity.dart
│   │   │   │   │   └── home_section_entity.dart
│   │   │   │   ├── repositories/
│   │   │   │   │   └── home_repository.dart
│   │   │   │   └── usecases/
│   │   │   │       ├── get_home_data_usecase.dart
│   │   │   │       └── get_home_banners_usecase.dart
│   │   │   └── presentation/
│   │   │       ├── bindings/
│   │   │       │   └── home_binding.dart
│   │   │       ├── controllers/
│   │   │       │   └── home_controller.dart
│   │   │       ├── screens/
│   │   │       │   └── home_screen.dart
│   │   │       └── widgets/
│   │   │           ├── home_header.dart
│   │   │           ├── home_banner_slider.dart
│   │   │           ├── category_section.dart
│   │   │           ├── featured_products_section.dart
│   │   │           ├── popular_products_section.dart
│   │   │           └── recommended_products_section.dart
│   │   │
│   │   ├── dashboard/
│   │   │   ├── data/
│   │   │   │   ├── datasources/
│   │   │   │   │   └── dashboard_remote_datasource.dart
│   │   │   │   ├── models/
│   │   │   │   │   ├── dashboard_stats_model.dart
│   │   │   │   │   ├── sales_chart_model.dart
│   │   │   │   │   └── dashboard_activity_model.dart
│   │   │   │   └── repositories/
│   │   │   │       └── dashboard_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   │   ├── dashboard_stats_entity.dart
│   │   │   │   │   ├── sales_chart_entity.dart
│   │   │   │   │   └── dashboard_activity_entity.dart
│   │   │   │   ├── repositories/
│   │   │   │   │   └── dashboard_repository.dart
│   │   │   │   └── usecases/
│   │   │   │       ├── get_dashboard_stats_usecase.dart
│   │   │   │       ├── get_sales_chart_usecase.dart
│   │   │   │       └── get_recent_activities_usecase.dart
│   │   │   └── presentation/
│   │   │       ├── bindings/
│   │   │       │   └── dashboard_binding.dart
│   │   │       ├── controllers/
│   │   │       │   └── dashboard_controller.dart
│   │   │       ├── screens/
│   │   │       │   └── dashboard_screen.dart
│   │   │       └── widgets/
│   │   │           ├── dashboard_header.dart
│   │   │           ├── statistics_card.dart
│   │   │           ├── sales_chart.dart
│   │   │           ├── revenue_card.dart
│   │   │           ├── recent_orders.dart
│   │   │           └── recent_activities.dart
│   │   │
│   │   ├── catalog/
│   │   │   ├── data/
│   │   │   │   ├── datasources/
│   │   │   │   │   └── catalog_remote_datasource.dart
│   │   │   │   ├── models/
│   │   │   │   │   ├── catalog_model.dart
│   │   │   │   │   └── catalog_filter_model.dart
│   │   │   │   └── repositories/
│   │   │   │       └── catalog_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   │   └── catalog_entity.dart
│   │   │   │   ├── repositories/
│   │   │   │   │   └── catalog_repository.dart
│   │   │   │   └── usecases/
│   │   │   │       ├── get_catalog_usecase.dart
│   │   │   │       └── filter_catalog_usecase.dart
│   │   │   └── presentation/
│   │   │       ├── bindings/
│   │   │       │   └── catalog_binding.dart
│   │   │       ├── controllers/
│   │   │       │   └── catalog_controller.dart
│   │   │       ├── screens/
│   │   │       │   └── catalog_screen.dart
│   │   │       └── widgets/
│   │   │           ├── catalog_header.dart
│   │   │           ├── catalog_grid.dart
│   │   │           ├── catalog_filter.dart
│   │   │           ├── catalog_sort.dart
│   │   │           └── catalog_view_toggle.dart
│   │   │
│   │   ├── category/
│   │   │   ├── data/
│   │   │   │   ├── datasources/
│   │   │   │   │   └── category_remote_datasource.dart
│   │   │   │   ├── models/
│   │   │   │   │   ├── category_model.dart
│   │   │   │   │   └── category_tree_model.dart
│   │   │   │   └── repositories/
│   │   │   │       └── category_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   │   └── category_entity.dart
│   │   │   │   ├── repositories/
│   │   │   │   │   └── category_repository.dart
│   │   │   │   └── usecases/
│   │   │   │       ├── get_categories_usecase.dart
│   │   │   │       ├── get_category_detail_usecase.dart
│   │   │   │       └── get_category_tree_usecase.dart
│   │   │   └── presentation/
│   │   │       ├── bindings/
│   │   │       │   └── category_binding.dart
│   │   │       ├── controllers/
│   │   │       │   └── category_controller.dart
│   │   │       ├── screens/
│   │   │       │   ├── category_screen.dart
│   │   │       │   └── category_detail_screen.dart
│   │   │       └── widgets/
│   │   │           ├── category_card.dart
│   │   │           ├── category_list.dart
│   │   │           ├── category_grid.dart
│   │   │           └── category_selector.dart
│   │   │
│   │   ├── brand/
│   │   │   ├── data/
│   │   │   │   ├── datasources/
│   │   │   │   │   └── brand_remote_datasource.dart
│   │   │   │   ├── models/
│   │   │   │   │   └── brand_model.dart
│   │   │   │   └── repositories/
│   │   │   │       └── brand_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   │   └── brand_entity.dart
│   │   │   │   ├── repositories/
│   │   │   │   │   └── brand_repository.dart
│   │   │   │   └── usecases/
│   │   │   │       ├── get_brands_usecase.dart
│   │   │   │       └── get_brand_products_usecase.dart
│   │   │   └── presentation/
│   │   │       ├── bindings/
│   │   │       │   └── brand_binding.dart
│   │   │       ├── controllers/
│   │   │       │   └── brand_controller.dart
│   │   │       ├── screens/
│   │   │       │   ├── brand_screen.dart
│   │   │       │   └── brand_detail_screen.dart
│   │   │       └── widgets/
│   │   │           ├── brand_card.dart
│   │   │           ├── brand_grid.dart
│   │   │           └── brand_header.dart
│   │   │
│   │   ├── product/
│   │   │   ├── data/
│   │   │   │   ├── datasources/
│   │   │   │   │   ├── product_remote_datasource.dart
│   │   │   │   │   └── product_local_datasource.dart
│   │   │   │   ├── models/
│   │   │   │   │   ├── product_model.dart
│   │   │   │   │   ├── product_image_model.dart
│   │   │   │   │   ├── product_variant_model.dart
│   │   │   │   │   ├── product_option_model.dart
│   │   │   │   │   └── product_response_model.dart
│   │   │   │   ├── repositories/
│   │   │   │   │   └── product_repository_impl.dart
│   │   │   │   └── mappers/
│   │   │   │       └── product_mapper.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   │   ├── product_entity.dart
│   │   │   │   │   ├── product_image_entity.dart
│   │   │   │   │   ├── product_variant_entity.dart
│   │   │   │   │   └── product_option_entity.dart
│   │   │   │   ├── repositories/
│   │   │   │   │   └── product_repository.dart
│   │   │   │   └── usecases/
│   │   │   │       ├── get_products_usecase.dart
│   │   │   │       ├── get_product_detail_usecase.dart
│   │   │   │       ├── search_products_usecase.dart
│   │   │   │       ├── get_featured_products_usecase.dart
│   │   │   │       └── get_related_products_usecase.dart
│   │   │   └── presentation/
│   │   │       ├── bindings/
│   │   │       │   └── product_binding.dart
│   │   │       ├── controllers/
│   │   │       │   ├── product_controller.dart
│   │   │       │   └── product_detail_controller.dart
│   │   │       ├── screens/
│   │   │       │   ├── product_list_screen.dart
│   │   │       │   └── product_detail_screen.dart
│   │   │       └── widgets/
│   │   │           ├── product_card.dart
│   │   │           ├── product_grid.dart
│   │   │           ├── product_list.dart
│   │   │           ├── product_image_gallery.dart
│   │   │           ├── product_price.dart
│   │   │           ├── product_rating.dart
│   │   │           ├── product_variant_selector.dart
│   │   │           ├── product_option_selector.dart
│   │   │           ├── product_quantity_selector.dart
│   │   │           └── related_products.dart
│   │   │
│   │   ├── search/
│   │   │   ├── data/
│   │   │   │   ├── datasources/
│   │   │   │   │   └── search_remote_datasource.dart
│   │   │   │   ├── models/
│   │   │   │   │   ├── search_result_model.dart
│   │   │   │   │   └── search_history_model.dart
│   │   │   │   └── repositories/
│   │   │   │       └── search_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   │   └── search_result_entity.dart
│   │   │   │   ├── repositories/
│   │   │   │   │   └── search_repository.dart
│   │   │   │   └── usecases/
│   │   │   │       ├── search_products_usecase.dart
│   │   │   │       ├── get_search_history_usecase.dart
│   │   │   │       └── clear_search_history_usecase.dart
│   │   │   └── presentation/
│   │   │       ├── bindings/
│   │   │       │   └── search_binding.dart
│   │   │       ├── controllers/
│   │   │       │   └── search_controller.dart
│   │   │       ├── screens/
│   │   │       │   └── search_screen.dart
│   │   │       └── widgets/
│   │   │           ├── search_bar.dart
│   │   │           ├── search_history.dart
│   │   │           ├── search_suggestions.dart
│   │   │           ├── search_results.dart
│   │   │           └── search_filter.dart
│   │   │
│   │   ├── cart/
│   │   │   ├── data/
│   │   │   │   ├── datasources/
│   │   │   │   │   ├── cart_remote_datasource.dart
│   │   │   │   │   └── cart_local_datasource.dart
│   │   │   │   ├── models/
│   │   │   │   │   ├── cart_model.dart
│   │   │   │   │   └── cart_item_model.dart
│   │   │   │   └── repositories/
│   │   │   │       └── cart_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   │   ├── cart_entity.dart
│   │   │   │   │   └── cart_item_entity.dart
│   │   │   │   ├── repositories/
│   │   │   │   │   └── cart_repository.dart
│   │   │   │   └── usecases/
│   │   │   │       ├── get_cart_usecase.dart
│   │   │   │       ├── add_to_cart_usecase.dart
│   │   │   │       ├── update_cart_item_usecase.dart
│   │   │   │       ├── remove_cart_item_usecase.dart
│   │   │   │       └── clear_cart_usecase.dart
│   │   │   └── presentation/
│   │   │       ├── bindings/
│   │   │       │   └── cart_binding.dart
│   │   │       ├── controllers/
│   │   │       │   └── cart_controller.dart
│   │   │       ├── screens/
│   │   │       │   └── cart_screen.dart
│   │   │       └── widgets/
│   │   │           ├── cart_item_card.dart
│   │   │           ├── cart_item_list.dart
│   │   │           ├── cart_quantity_selector.dart
│   │   │           ├── cart_summary.dart
│   │   │           ├── cart_coupon_input.dart
│   │   │           └── cart_empty_state.dart
│   │   │
│   │   ├── wishlist/
│   │   │   ├── data/
│   │   │   │   ├── datasources/
│   │   │   │   │   └── wishlist_remote_datasource.dart
│   │   │   │   ├── models/
│   │   │   │   │   └── wishlist_item_model.dart
│   │   │   │   └── repositories/
│   │   │   │       └── wishlist_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   │   └── wishlist_item_entity.dart
│   │   │   │   ├── repositories/
│   │   │   │   │   └── wishlist_repository.dart
│   │   │   │   └── usecases/
│   │   │   │       ├── get_wishlist_usecase.dart
│   │   │   │       ├── add_wishlist_usecase.dart
│   │   │   │       └── remove_wishlist_usecase.dart
│   │   │   └── presentation/
│   │   │       ├── bindings/
│   │   │       │   └── wishlist_binding.dart
│   │   │       ├── controllers/
│   │   │       │   └── wishlist_controller.dart
│   │   │       ├── screens/
│   │   │       │   └── wishlist_screen.dart
│   │   │       └── widgets/
│   │   │           ├── wishlist_item_card.dart
│   │   │           ├── wishlist_grid.dart
│   │   │           └── wishlist_empty_state.dart
│   │   │
│   │   ├── checkout/
│   │   │   ├── data/
│   │   │   │   ├── datasources/
│   │   │   │   │   └── checkout_remote_datasource.dart
│   │   │   │   ├── models/
│   │   │   │   │   ├── checkout_model.dart
│   │   │   │   │   ├── checkout_address_model.dart
│   │   │   │   │   ├── checkout_summary_model.dart
│   │   │   │   │   └── placed_order_model.dart
│   │   │   │   └── repositories/
│   │   │   │       └── checkout_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   │   ├── checkout_entity.dart
│   │   │   │   │   └── checkout_summary_entity.dart
│   │   │   │   ├── repositories/
│   │   │   │   │   └── checkout_repository.dart
│   │   │   │   └── usecases/
│   │   │   │       ├── get_checkout_summary_usecase.dart
│   │   │   │       ├── validate_checkout_usecase.dart
│   │   │   │       └── place_order_usecase.dart
│   │   │   └── presentation/
│   │   │       ├── bindings/
│   │   │       │   └── checkout_binding.dart
│   │   │       ├── controllers/
│   │   │       │   └── checkout_controller.dart
│   │   │       ├── screens/
│   │   │       │   ├── checkout_screen.dart
│   │   │       │   ├── checkout_address_screen.dart
│   │   │       │   └── checkout_confirmation_screen.dart
│   │   │       └── widgets/
│   │   │           ├── checkout_address_section.dart
│   │   │           ├── checkout_delivery_section.dart
│   │   │           ├── checkout_payment_section.dart
│   │   │           ├── checkout_order_summary.dart
│   │   │           └── checkout_place_order_button.dart
│   │   │
│   │   ├── payment/
│   │   │   ├── data/
│   │   │   │   ├── datasources/
│   │   │   │   │   └── payment_remote_datasource.dart
│   │   │   │   ├── models/
│   │   │   │   │   ├── payment_model.dart
│   │   │   │   │   ├── payment_method_model.dart
│   │   │   │   │   ├── payment_request_model.dart
│   │   │   │   │   └── payment_response_model.dart
│   │   │   │   └── repositories/
│   │   │   │       └── payment_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   │   ├── payment_entity.dart
│   │   │   │   │   └── payment_method_entity.dart
│   │   │   │   ├── repositories/
│   │   │   │   │   └── payment_repository.dart
│   │   │   │   └── usecases/
│   │   │   │       ├── get_payment_methods_usecase.dart
│   │   │   │       ├── create_payment_usecase.dart
│   │   │   │       ├── verify_payment_usecase.dart
│   │   │       │   └── get_payment_status_usecase.dart
│   │   │   └── presentation/
│   │   │       ├── bindings/
│   │   │       │   └── payment_binding.dart
│   │   │       ├── controllers/
│   │   │       │   └── payment_controller.dart
│   │   │       ├── screens/
│   │   │       │   ├── payment_screen.dart
│   │   │       │   ├── payment_qr_screen.dart
│   │   │       │   ├── payment_success_screen.dart
│   │   │       │   └── payment_failed_screen.dart
│   │   │       └── widgets/
│   │   │           ├── payment_method_card.dart
│   │   │           ├── payment_method_list.dart
│   │   │           ├── payment_qr_code.dart
│   │   │           ├── payment_countdown.dart
│   │   │           └── payment_status_card.dart
│   │   │
│   │   ├── orders/
│   │   │   ├── data/
│   │   │   │   ├── datasources/
│   │   │   │   │   └── order_remote_datasource.dart
│   │   │   │   ├── models/
│   │   │   │   │   ├── order_model.dart
│   │   │   │   │   ├── order_item_model.dart
│   │   │   │   │   ├── order_status_model.dart
│   │   │   │   │   └── order_tracking_model.dart
│   │   │   │   └── repositories/
│   │   │   │       └── order_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   │   ├── order_entity.dart
│   │   │   │   │   ├── order_item_entity.dart
│   │   │   │   │   └── order_tracking_entity.dart
│   │   │   │   ├── repositories/
│   │   │   │   │   └── order_repository.dart
│   │   │   │   └── usecases/
│   │   │   │       ├── get_orders_usecase.dart
│   │   │   │       ├── get_order_detail_usecase.dart
│   │   │   │       ├── track_order_usecase.dart
│   │   │   │       ├── cancel_order_usecase.dart
│   │   │   │       └── reorder_usecase.dart
│   │   │   └── presentation/
│   │   │       ├── bindings/
│   │   │       │   └── order_binding.dart
│   │   │       ├── controllers/
│   │   │       │   ├── order_controller.dart
│   │   │       │   └── order_detail_controller.dart
│   │   │       ├── screens/
│   │   │       │   ├── order_list_screen.dart
│   │   │       │   ├── order_detail_screen.dart
│   │   │       │   └── order_tracking_screen.dart
│   │   │       └── widgets/
│   │   │           ├── order_card.dart
│   │   │           ├── order_item_card.dart
│   │   │           ├── order_status_badge.dart
│   │   │           ├── order_timeline.dart
│   │   │           ├── order_tracking_map.dart
│   │   │           └── order_empty_state.dart
│   │   │
│   │   ├── profile/
│   │   │   ├── data/
│   │   │   │   ├── datasources/
│   │   │   │   │   └── profile_remote_datasource.dart
│   │   │   │   ├── models/
│   │   │   │   │   ├── profile_model.dart
│   │   │   │   │   └── profile_update_model.dart
│   │   │   │   └── repositories/
│   │   │   │       └── profile_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   │   └── profile_entity.dart
│   │   │   │   ├── repositories/
│   │   │   │   │   └── profile_repository.dart
│   │   │   │   └── usecases/
│   │   │   │       ├── get_profile_usecase.dart
│   │   │   │       ├── update_profile_usecase.dart
│   │   │   │       ├── upload_avatar_usecase.dart
│   │   │       │   └── change_password_usecase.dart
│   │   │   └── presentation/
│   │   │       ├── bindings/
│   │   │       │   └── profile_binding.dart
│   │   │       ├── controllers/
│   │   │       │   └── profile_controller.dart
│   │   │       ├── screens/
│   │   │       │   ├── profile_screen.dart
│   │   │       │   ├── edit_profile_screen.dart
│   │   │       │   └── change_password_screen.dart
│   │   │       └── widgets/
│   │   │           ├── profile_header.dart
│   │   │           ├── profile_avatar.dart
│   │   │           ├── profile_information.dart
│   │   │           ├── profile_menu.dart
│   │   │           └── profile_edit_form.dart
│   │   │
│   │   ├── address/
│   │   │   ├── data/
│   │   │   │   ├── datasources/
│   │   │   │   │   └── address_remote_datasource.dart
│   │   │   │   ├── models/
│   │   │   │   │   └── address_model.dart
│   │   │   │   └── repositories/
│   │   │   │       └── address_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   │   └── address_entity.dart
│   │   │   │   ├── repositories/
│   │   │   │   │   └── address_repository.dart
│   │   │   │   └── usecases/
│   │   │   │       ├── get_addresses_usecase.dart
│   │   │   │       ├── create_address_usecase.dart
│   │   │   │       ├── update_address_usecase.dart
│   │   │   │       ├── delete_address_usecase.dart
│   │   │   │       └── set_default_address_usecase.dart
│   │   │   └── presentation/
│   │   │       ├── bindings/
│   │   │       │   └── address_binding.dart
│   │   │       ├── controllers/
│   │   │       │   └── address_controller.dart
│   │   │       ├── screens/
│   │   │       │   ├── address_list_screen.dart
│   │   │       │   ├── add_address_screen.dart
│   │   │       │   └── edit_address_screen.dart
│   │   │       └── widgets/
│   │   │           ├── address_card.dart
│   │   │           ├── address_form.dart
│   │   │           ├── address_selector.dart
│   │   │           └── address_map_picker.dart
│   │   │
│   │   ├── notification/
│   │   │   ├── data/
│   │   │   │   ├── datasources/
│   │   │   │   │   ├── notification_remote_datasource.dart
│   │   │   │   │   └── notification_local_datasource.dart
│   │   │   │   ├── models/
│   │   │   │   │   └── notification_model.dart
│   │   │   │   └── repositories/
│   │   │   │       └── notification_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   │   └── notification_entity.dart
│   │   │   │   ├── repositories/
│   │   │   │   │   └── notification_repository.dart
│   │   │   │   └── usecases/
│   │   │   │       ├── get_notifications_usecase.dart
│   │   │   │       ├── mark_as_read_usecase.dart
│   │   │   │       ├── mark_all_as_read_usecase.dart
│   │   │   │       └── delete_notification_usecase.dart
│   │   │   └── presentation/
│   │   │       ├── bindings/
│   │   │       │   └── notification_binding.dart
│   │   │       ├── controllers/
│   │   │       │   └── notification_controller.dart
│   │   │       ├── screens/
│   │   │       │   └── notification_screen.dart
│   │   │       └── widgets/
│   │   │           ├── notification_card.dart
│   │   │           ├── notification_list.dart
│   │   │           ├── notification_badge.dart
│   │   │           └── notification_empty_state.dart
│   │   │
│   │   ├── settings/
│   │   │   ├── data/
│   │   │   │   ├── datasources/
│   │   │   │   │   └── settings_local_datasource.dart
│   │   │   │   ├── models/
│   │   │   │   │   └── settings_model.dart
│   │   │   │   └── repositories/
│   │   │   │       └── settings_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   │   └── settings_entity.dart
│   │   │   │   ├── repositories/
│   │   │   │   │   └── settings_repository.dart
│   │   │   │   └── usecases/
│   │   │   │       ├── get_settings_usecase.dart
│   │   │   │       ├── update_theme_usecase.dart
│   │   │   │       ├── update_language_usecase.dart
│   │   │   │       └── update_notification_settings_usecase.dart
│   │   │   └── presentation/
│   │   │       ├── bindings/
│   │   │       │   └── settings_binding.dart
│   │   │       ├── controllers/
│   │   │       │   └── settings_controller.dart
│   │   │       ├── screens/
│   │   │       │   ├── settings_screen.dart
│   │   │       │   ├── language_settings_screen.dart
│   │   │       │   ├── theme_settings_screen.dart
│   │   │       │   ├── notification_settings_screen.dart
│   │   │       │   ├── privacy_settings_screen.dart
│   │   │       │   └── about_screen.dart
│   │   │       └── widgets/
│   │   │           ├── settings_tile.dart
│   │   │           ├── language_selector.dart
│   │   │           ├── theme_selector.dart
│   │   │           └── notification_toggle.dart
│   │   │
│   │   ├── admin/
│   │   │   ├── authorization/
│   │   │   │   ├── data/
│   │   │   │   │   ├── datasources/
│   │   │   │   │   ├── models/
│   │   │   │   │   └── repositories/
│   │   │   │   ├── domain/
│   │   │   │   │   ├── entities/
│   │   │   │   │   ├── repositories/
│   │   │   │   │   └── usecases/
│   │   │   │   └── presentation/
│   │   │   │       ├── bindings/
│   │   │   │       ├── controllers/
│   │   │   │       ├── screens/
│   │   │   │       └── widgets/
│   │   │   ├── user_management/
│   │   │   ├── role_management/
│   │   │   ├── permission_management/
│   │   │   ├── product_management/
│   │   │   ├── category_management/
│   │   │   ├── brand_management/
│   │   │   ├── order_management/
│   │   │   └── admin_settings/
│   │   │
│   │   ├── inventory/
│   │   │   ├── data/
│   │   │   │   ├── datasources/
│   │   │   │   ├── models/
│   │   │   │   └── repositories/
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   ├── repositories/
│   │   │   │   └── usecases/
│   │   │   └── presentation/
│   │   │       ├── bindings/
│   │   │       ├── controllers/
│   │   │       ├── screens/
│   │   │       └── widgets/
│   │   │
│   │   ├── warehouse/
│   │   │   ├── data/
│   │   │   │   ├── datasources/
│   │   │   │   ├── models/
│   │   │   │   └── repositories/
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   ├── repositories/
│   │   │   │   └── usecases/
│   │   │   └── presentation/
│   │   │       ├── bindings/
│   │   │       ├── controllers/
│   │   │       ├── screens/
│   │   │       └── widgets/
│   │   │
│   │   ├── pos/
│   │   │   ├── data/
│   │   │   │   ├── datasources/
│   │   │   │   │   ├── pos_remote_datasource.dart
│   │   │   │   │   └── pos_local_datasource.dart
│   │   │   │   ├── models/
│   │   │   │   │   ├── pos_cart_model.dart
│   │   │   │   │   ├── pos_order_model.dart
│   │   │   │   │   ├── pos_payment_model.dart
│   │   │   │   │   └── pos_session_model.dart
│   │   │   │   └── repositories/
│   │   │   │       └── pos_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   ├── repositories/
│   │   │   │   └── usecases/
│   │   │   └── presentation/
│   │   │       ├── bindings/
│   │   │       │   └── pos_binding.dart
│   │   │       ├── controllers/
│   │   │       │   ├── pos_controller.dart
│   │   │       │   ├── pos_cart_controller.dart
│   │   │       │   └── pos_checkout_controller.dart
│   │   │       ├── screens/
│   │   │       │   ├── pos_screen.dart
│   │   │       │   ├── pos_checkout_screen.dart
│   │   │       │   └── pos_receipt_screen.dart
│   │   │       └── widgets/
│   │   │           ├── pos_product_grid.dart
│   │   │           ├── pos_cart_panel.dart
│   │   │           ├── pos_payment_dialog.dart
│   │   │           ├── pos_customer_selector.dart
│   │   │           └── pos_receipt_preview.dart
│   │   │
│   │   ├── coupon/
│   │   ├── review/
│   │   ├── shipping/
│   │   ├── returns/
│   │   ├── tax/
│   │   ├── reports/
│   │   ├── customers/
│   │   ├── suppliers/
│   │   ├── purchase/
│   │   ├── support/
│   │   ├── chat/
│   │   ├── analytics/
│   │   ├── promotion/
│   │   └── branch/
│   │
│   ├── shared/
│   │   ├── widgets/
│   │   ├── models/
│   │   ├── enums/
│   │   └── components/
│   │
│   └── generated/
│       └── assets.gen.dart
│
├── test/
│   ├── core/
│   │   ├── network/
│   │   ├── storage/
│   │   └── utils/
│   ├── features/
│   │   ├── auth/
│   │   ├── home/
│   │   ├── dashboard/
│   │   ├── product/
│   │   ├── category/
│   │   ├── cart/
│   │   ├── checkout/
│   │   ├── payment/
│   │   ├── orders/
│   │   ├── profile/
│   │   ├── inventory/
│   │   └── pos/
│   ├── mocks/
│   └── helpers/
│
├── integration_test/
│   ├── auth_flow_test.dart
│   ├── product_flow_test.dart
│   ├── cart_flow_test.dart
│   ├── checkout_flow_test.dart
│   └── payment_flow_test.dart
│
├── .env.development
├── .env.production
├── .gitignore
├── analysis_options.yaml
├── pubspec.yaml
├── pubspec.lock
└── README.md
# lost_found_app
