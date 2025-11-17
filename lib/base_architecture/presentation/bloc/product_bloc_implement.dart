import 'package:clean_practice/base_architecture/domain/model/product_model.dart';
import 'package:clean_practice/base_architecture/domain/repository/api_repository.dart';
import 'package:clean_practice/base_architecture/presentation/bloc/api_event.dart';
import 'package:clean_practice/base_architecture/presentation/bloc/api_state.dart';
import 'package:clean_practice/base_architecture/presentation/bloc/base_bloc.dart';

class ProductBloc extends Bloc<ApiEvent, ApiState> {
  final ApiRepository apiRepository;

  ProductBloc({
    required this.apiRepository,
  }) : super(const ApiInitial()) {
    on<FetchDataEvent<List<Product>>>(_onFetchProducts);
    on<FetchDataEvent<Product>>(_onFetchProductById);
    on<CreateDataEvent<Product, Product>>(_onCreateProduct);
    on<UpdateDataEvent<Product, Product>>(_onUpdateProduct);
    on<DeleteDataEvent>(_onDeleteProduct);
  }

  Future<void> _onFetchProducts(
      FetchDataEvent<List<Product>> event, Emitter<ApiState> emit) async {
    emit(const ApiLoading());
    try {
      var response = await apiRepository.get<List<Product>>(
        event.endpoint,
        event.parser,
        isList: event.isList,
      );

      if (response.success && response.data != null) {
        emit(ApiSuccess<List<Product>>(response.data!));
      } else {
        emit(ApiFailure(response.message ?? 'Failed to fetch products',
            statusCode: response.statusCode));
      }
    } catch (e) {
      emit(ApiFailure('An unexpected error occurred: $e'));
    }
  }

  Future<void> _onFetchProductById(
      FetchDataEvent<Product> event, Emitter<ApiState> emit) async {
    emit(const ApiLoading());
    try {
      final response = await apiRepository.get<Product>(
        event.endpoint, // e.g., 'products/123'
        event.parser,
        queryParams: event.queryParams,
      );
      if (response.success && response.data != null) {
        emit(ApiSuccess<Product>(response.data!));
      } else {
        emit(ApiFailure(response.message ?? 'Failed to fetch product by ID',
            statusCode: response.statusCode));
      }
    } catch (e) {
      emit(ApiFailure('An unexpected error occurred: $e'));
    }
  }

  Future<void> _onCreateProduct(
      CreateDataEvent<Product, Product> event, Emitter<ApiState> emit) async {
    emit(const ApiLoading());
    try {
      final response = await apiRepository.post<Product, Product>(
        event.endpoint, // e.g., 'products'
        event.data,
        event.parser,
      );
      if (response.success && response.data != null) {
        emit(ApiSuccess<Product>(response.data!));
      } else {
        emit(ApiFailure(response.message ?? 'Failed to create product',
            statusCode: response.statusCode));
      }
    } catch (e) {
      emit(ApiFailure('An unexpected error occurred: $e'));
    }
  }

  Future<void> _onUpdateProduct(
      UpdateDataEvent<Product, Product> event, Emitter<ApiState> emit) async {
    emit(const ApiLoading());
    try {
      final response = await apiRepository.put<Product, Product>(
        event.endpoint, // e.g., 'products'
        event.id,
        event.data,
        event.parser,
      );
      if (response.success && response.data != null) {
        emit(ApiSuccess<Product>(response.data!));
      } else {
        emit(ApiFailure(response.message ?? 'Failed to update product',
            statusCode: response.statusCode));
      }
    } catch (e) {
      emit(ApiFailure('An unexpected error occurred: $e'));
    }
  }

  Future<void> _onDeleteProduct(
      DeleteDataEvent event, Emitter<ApiState> emit) async {
    emit(const ApiLoading());
    try {
      final response = await apiRepository.delete(
        event.endpoint, // e.g., 'products'
        event.id,
      );
      if (response.success) {
        emit(ApiOperationSuccess('Product ${event.id} deleted successfully'));
      } else {
        emit(ApiFailure(response.message ?? 'Failed to delete product',
            statusCode: response.statusCode));
      }
    } catch (e) {
      emit(ApiFailure('An unexpected error occurred: $e'));
    }
  }
}

class ProductBlocImpl extends BaseBloc<Product> {
  ProductBlocImpl({required super.crudUsecase});

  void fetchAllProducts() {
    add(FetchDataEvent<List<Product>>(
      endpoint: 'products',
      parser: (json) => (json as List<dynamic>)
          .map((e) => Product().fromMap(e as Map<String, dynamic>))
          .toList(),
      isList: true,
    ));
  }

  void fetchProductById(String id) {
    add(FetchDataEvent<Product>(
      endpoint: 'products/$id',
      queryParams: {'id': id},
      parser: (json) => Product().fromMap(json as Map<String, dynamic>),
      isList: false,
    ));
  }

  void createProduct(Product newProductData) {
    add(CreateDataEvent<Product, Product>(
      endpoint: 'products',
      data: newProductData,
      parser: (json) => Product().fromMap(json as Map<String, dynamic>),
    ));
  }

  void updateProduct(Product updatedProductData) {
    add(UpdateDataEvent<Product, Product>(
      endpoint: 'products', 
      id: updatedProductData.id,
      data: updatedProductData,
      parser: (json) => Product().fromMap(json as Map<String, dynamic>),
    ));
  }

  void deleteProduct(int id) {
    add(DeleteDataEvent(
      endpoint: 'products',
      id: id,
    ));
  }
}
