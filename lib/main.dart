

import 'dart:developer';

import 'package:clean_practice/base_architecture/data/local_datasource/token_manager.dart';
import 'package:clean_practice/base_architecture/data/network_datasource/http_network.dart';
import 'package:clean_practice/base_architecture/domain/model/product_model.dart';
import 'package:clean_practice/base_architecture/domain/repository/api_repository.dart';
import 'package:clean_practice/base_architecture/presentation/bloc/api_event.dart';
import 'package:clean_practice/base_architecture/presentation/bloc/api_state.dart';
import 'package:clean_practice/base_architecture/presentation/bloc/product_bloc_implement.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';



void main() async {
  await Hive.initFlutter();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Product Listing App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: MultiRepositoryProvider(
        providers: [
          RepositoryProvider<TokenManager>(
            create: (context) => TokenManager(),
          ),
          RepositoryProvider<ApiRepository>(
            create: (context) => ApiRepository<Product>(
              networkClient: HttpNetworkClient(), 
              tokenManager: TokenManager(),
            )
            //  ApiRepositoryWithLocalStorage(
            //   networkClient: HttpNetworkClient(),
            //   localDataSource: HiveLocalDataSourceImpl(
            //     boxname: "Product",
            //     entityFactory: () => ProductEntity(id: 0),
            //     registerAdapterCallback: () => ProductEntity.register(),
            //   ),
            //   tokenManager: RepositoryProvider.of<TokenManager>(context),
            // ),
          ),

            RepositoryProvider<ApiRepository>(
            create: (context) => ApiRepository<Product>(
              networkClient: HttpNetworkClient(), 
              tokenManager: TokenManager(),
            )
          ),
        ],
        child: BlocProvider(
          create:(context)=> ProductBloc(
            apiRepository: RepositoryProvider.of<ApiRepository<Product>>(context)
            
            ,
          )..add(FetchDataEvent<List<Product>>(
                endpoint: 'products',
                parser: (json) {
                  return (json as List<dynamic>)
                      .map((e) => Product().fromMap(e as Map<String, dynamic>))
                      .toList();
                },
                queryParams: null,
                isList: true,
              ),),
        )
        //  BlocProvider<ProductBloc>(
        //   create: (context) => ProductBloc<Product>(
        //     apiRepository:
        //         RepositoryProvider.of<ApiRepository<Product>>(context),
        //   )..add(
        //       FetchDataEvent<List<Product>>(
        //         endpoint: 'products',
        //         parser: (json) {
        //           return (json as List<dynamic>)
        //               .map((e) => Product().fromMap(e as Map<String, dynamic>))
        //               .toList();
        //         },
        //         queryParams: null,
        //         isList: true,
        //       ),
        //     ),
        //   child: const ProductsPage(),
        // ),
      ),
    );
  }
}

class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            onPressed: () {
              _addNewProduct(context);
            },
            icon: const Icon(Icons.add),
          )
        ],
      ),
      body: BlocBuilder<ProductBloc, ApiState>(
        builder: (context, state) {
          log("state is ${state.toString()}");
          if (state is ApiLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is ApiSuccess<List<Product>>) {
            return ListView.builder(
              itemCount: state.data.length,
              itemBuilder: (context, index) {
                final product = state.data[index];
                return Card(
                  margin: const EdgeInsets.all(8.0),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(product.title ?? "",
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                        Text('\$${product.price!.toStringAsFixed(2)}'),
                        Text('Category: ${product.category}'),
                        Text(
                            'Rating: ${product.rating?.rate} (${product.rating?.count} reviews)'),
                        // Image.network(product.image, height: 100, width: 100), // Image ပြချင်ရင်
                      ],
                    ),
                  ),
                );
              },
            );
          } else if (state is ApiSuccess<Product>) {
            final product = state.data;
            return Card(
              margin: const EdgeInsets.all(8.0),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.title ?? "",
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('\$${product.price!.toStringAsFixed(2)}'),
                    Text('Category: ${product.category}'),
                    Text(
                        'Rating: ${product.rating?.rate} (${product.rating?.count} reviews)'),
                    // Image.network(product.image, height: 100, width: 100), // Image ပြချင်ရင်
                  ],
                ),
              ),
            );
          } else if (state is ApiFailure) {
            log("error * ${state.message}");
            return Center(child: Text('Error: ${state.message}'));
          }
          return const Center(child: Text('No products loaded.'));
        },
      ),
    );
  }

  void _addNewProduct(BuildContext context) {
    final newProduct = Product(
      title:
          "New Test Product ${DateTime.now().second}", // ခဏခဏ စမ်းနိုင်ဖို့ title ကို ပြောင်းလဲပေးထားပါတယ်။
      price: 13.5,
      description: "This is a new test product description.",
      category: "electronics",
      image: "https://i.pravatar.cc",
    );

    context.read<ProductBloc>().add(
          CreateDataEvent<Product, Product>(
            endpoint: 'products',
            data: newProduct,
            parser: (json) => Product().fromMap(json as Map<String,
                dynamic>), // Response ကို Product အဖြစ် Parse လုပ်ဖို့
          ),
        );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Adding new product...')),
    );
  }
}
