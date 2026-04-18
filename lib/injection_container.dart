import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

// Core
import 'core/network/network_info.dart';

// Auth
import 'features/auth/data/datasources/auth_remote_datasource.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/sign_in_usecase.dart';
import 'features/auth/domain/usecases/sign_up_usecase.dart';
import 'features/auth/domain/usecases/sign_out_usecase.dart';
import 'features/auth/domain/usecases/get_current_user_usecase.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';

// Notebook
import 'features/notebook/data/datasources/notebook_local_datasource.dart';
import 'features/notebook/data/datasources/notebook_remote_datasource.dart';
import 'features/notebook/data/repositories/notebook_repository_impl.dart';
import 'features/notebook/domain/repositories/notebook_repository.dart';
import 'features/notebook/presentation/bloc/notebook_bloc.dart';
import 'features/canvas/presentation/bloc/canvas_bloc.dart';

// Classroom
import 'features/classroom/data/datasources/classroom_remote_datasource.dart';
import 'features/classroom/data/repositories/classroom_repository_impl.dart';
import 'features/classroom/domain/repositories/classroom_repository.dart';
import 'features/classroom/presentation/bloc/classroom_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  //------------------------------------------------------------
  // External
  //------------------------------------------------------------
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);
  sl.registerLazySingleton<FirebaseStorage>(() => FirebaseStorage.instance);
  sl.registerLazySingleton<InternetConnection>(() => InternetConnection());

  //------------------------------------------------------------
  // Core
  //------------------------------------------------------------
  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(sl<InternetConnection>()),
  );

  //------------------------------------------------------------
  // Auth Feature
  //------------------------------------------------------------
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(
      firebaseAuth: sl<FirebaseAuth>(),
      firestore: sl<FirebaseFirestore>(),
    ),
  );

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl<AuthRemoteDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );

  sl.registerLazySingleton(() => SignInUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => SignUpUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => SignOutUseCase(sl<AuthRepository>()));
  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl<AuthRepository>()));

  sl.registerLazySingleton<AuthBloc>(
    () => AuthBloc(
      signInUseCase: sl<SignInUseCase>(),
      signUpUseCase: sl<SignUpUseCase>(),
      signOutUseCase: sl<SignOutUseCase>(),
      getCurrentUserUseCase: sl<GetCurrentUserUseCase>(),
    ),
  );

  //------------------------------------------------------------
  // Notebook Feature
  //------------------------------------------------------------
  sl.registerLazySingleton<NotebookLocalDataSource>(
    () => NotebookLocalDataSourceImpl(),
  );

  sl.registerLazySingleton<NotebookRemoteDataSource>(
    () => NotebookRemoteDataSourceImpl(firestore: sl<FirebaseFirestore>()),
  );

  sl.registerLazySingleton<NotebookRepository>(
    () => NotebookRepositoryImpl(
      localDataSource: sl<NotebookLocalDataSource>(),
      remoteDataSource: sl<NotebookRemoteDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );

  sl.registerLazySingleton<NotebookBloc>(
    () => NotebookBloc(repository: sl<NotebookRepository>()),
  );

  //------------------------------------------------------------
  // Canvas Feature
  //------------------------------------------------------------
  sl.registerFactory<CanvasBloc>(() => CanvasBloc(
        repository: sl<NotebookRepository>(),
      ));

  //------------------------------------------------------------
  // Classroom Feature
  //------------------------------------------------------------
  sl.registerLazySingleton<ClassroomRemoteDataSource>(
    () => ClassroomRemoteDataSourceImpl(
      firestore: sl<FirebaseFirestore>(),
      storage: sl<FirebaseStorage>(),
    ),
  );

  sl.registerLazySingleton<ClassroomRepository>(
    () => ClassroomRepositoryImpl(remoteDataSource: sl<ClassroomRemoteDataSource>()),
  );

  sl.registerLazySingleton<ClassroomBloc>(
    () => ClassroomBloc(repository: sl<ClassroomRepository>()),
  );
}
