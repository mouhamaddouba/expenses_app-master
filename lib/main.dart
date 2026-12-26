import 'package:expenses_app/core/helper/snack_bar_message.dart';
import 'package:expenses_app/data/api/api_client.dart';
import 'package:expenses_app/data/models/employee_model.dart';
import 'package:expenses_app/domain/entities/employee/employee_entity.dart';
import 'package:expenses_app/presenter/blocs/authentication/auth/authentication_bloc.dart';
import 'package:expenses_app/presenter/constants.dart';
import 'package:expenses_app/presenter/pages/home/home_page.dart';
import 'package:expenses_app/presenter/pages/login/login_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive/hive.dart';
import 'data/data_sources/local_data_sources/authentication_local_data_source.dart';
import 'data/data_sources/local_data_sources/employee_local_data_source.dart';
import 'data/models/receipt_model.dart';
import 'domain/entities/receipt/receipt_entity.dart';
import 'domain/entities/user/user_entity.dart';
import 'injection_container.dart' as di;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();
  await Hive.initFlutter();
  Hive.registerAdapter(UserEntityAdapter());
  Hive.registerAdapter(ReceiptEntityAdapter());
  Hive.registerAdapter(EmployeeEntityAdapter());
  await Hive.openBox<UserEntity>('users');
  await Hive.openBox<ReceiptEntity>('receipts');
  await Hive.openBox<EmployeeEntity>('employees');

  runApp(
    BlocProvider(
      create: (context) => sl<AuthenticationBloc>()..add(AppStarted()),
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: Size(369, 760),
      builder: () => MaterialApp(
        theme: ThemeData(
            primaryColor: Constants.purple, accentColor: Constants.purple),
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: BlocListener<AuthenticationBloc, AuthenticationState>(
            listener: (context, state) {
              if (state is AuthenticationFailure) {
                showSnackBarMessage(context, state.errorMessage);
              }
            },
            child: BlocBuilder<AuthenticationBloc, AuthenticationState>(
              builder: (context, state) {
                if (state is AuthenticationAuthenticated) {
                  return HomePage();
                }
                if (state is AuthenticationUnAuthenticated) {
                  return LoginPage();
                }
                if (state is AuthenticationFailure) {
                  return SizedBox();
                }
                if (state is AuthenticationLoading) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: Constants.purple,
                    ),
                  );
                }
                return SizedBox();
              },
            ),
          ),
        ),
      ),
    );
  }
}
