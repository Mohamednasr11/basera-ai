import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/analysis/data/datasources/analysis_remote_data_source.dart';
import '../../features/analysis/data/repositories/analysis_repository_impl.dart';
import '../../features/analysis/data/repositories/prediction_repository_impl.dart';
import '../../features/analysis/domain/repositories/analysis_repository.dart';
import '../../features/analysis/domain/repositories/prediction_repository.dart';
import '../../features/analysis/domain/usecases/analyze_project_usecase.dart';
import '../../features/analysis/domain/usecases/get_report_usecase.dart';
import '../../features/analysis/presentation/bloc/analysis_bloc.dart';
import '../../features/analysis/presentation/cubit/analysis_cubit.dart';
import '../../features/authentication/data/datasources/auth_remote_data_source.dart';
import '../../features/authentication/data/repositories/auth_repository_impl.dart';
import '../../features/authentication/domain/repositories/auth_repository.dart';
import '../../features/authentication/domain/usecases/login_usecase.dart';
import '../../features/authentication/domain/usecases/register_usecase.dart';
import '../../features/authentication/presentation/cubit/auth_cubit.dart';
import '../../features/authentication/presentation/cubit/login_cubit.dart';
import '../../features/authentication/presentation/cubit/sign_up_cubit.dart';
import '../../features/dataQuality/data/datasources/data_quality_remote_data_source.dart';
import '../../features/dataQuality/data/repositories/data_quality_repository_impl.dart';
import '../../features/dataQuality/domain/repositories/data_quality_repository.dart';
import '../../features/dataQuality/domain/usecases/get_data_quality_usecase.dart';
import '../../features/dataQuality/presentation/cubit/data_quality_cubit.dart';
import '../../features/meta/data/datasources/meta_remote_data_source.dart';
import '../../features/meta/data/repositories/meta_repository_impl.dart';
import '../../features/meta/domain/repositories/meta_repository.dart';
import '../../features/meta/domain/usecases/get_meta_usecase.dart';
import '../../features/meta/presentation/cubit/meta_cubit.dart';
import '../../features/planYourProject/data/datasources/project_remote_data_source.dart';
import '../../features/planYourProject/data/repositories/project_repository_impl.dart';
import '../../features/planYourProject/domain/repositories/project_repository.dart';
import '../../features/planYourProject/domain/usecases/create_project_usecase.dart';
import '../../features/planYourProject/domain/usecases/patch_project_step_usecase.dart';
import '../../features/planYourProject/presentation/cubit/plan_your_project_cubit.dart';
import '../../features/saved_projects/data/datasources/saved_projects_remote_data_source.dart';
import '../../features/saved_projects/data/repositories/saved_projects_repository_impl.dart';
import '../../features/saved_projects/domain/repositories/saved_projects_repository.dart';
import '../../features/saved_projects/domain/usecases/delete_project_usecase.dart';
import '../../features/saved_projects/domain/usecases/get_saved_projects_usecase.dart';
import '../../features/saved_projects/presentation/cubit/saved_projects_cubit.dart';
import '../network/api_client.dart';
import '../network/dio_client.dart';
import '../network/network_info.dart';
import '../theme/theme_cubit.dart';

final sl = GetIt.instance;

Future<void> initServiceLocator() async {
  if (sl.isRegistered<SharedPreferences>()) return;

  // External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);

  // Core
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl());
  sl.registerLazySingleton(() => DioClient());
  sl.registerLazySingleton(() => ApiClient(dioClient: sl()));

  // Data Sources
  sl.registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSourceImpl(firebaseAuth: sl()));
  sl.registerLazySingleton<MetaRemoteDataSource>(() => MetaRemoteDataSourceImpl(apiClient: sl()));
  sl.registerLazySingleton<ProjectRemoteDataSource>(() => ProjectRemoteDataSourceImpl(apiClient: sl()));
  sl.registerLazySingleton<DataQualityRemoteDataSource>(() => DataQualityRemoteDataSourceImpl(apiClient: sl()));
  sl.registerLazySingleton<AnalysisRemoteDataSource>(() => AnalysisRemoteDataSourceImpl(apiClient: sl()));
  sl.registerLazySingleton<SavedProjectsRemoteDataSource>(() => SavedProjectsRemoteDataSourceImpl(apiClient: sl()));

  // Repositories
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(remoteDataSource: sl()));
  sl.registerLazySingleton<MetaRepository>(() => MetaRepositoryImpl(remoteDataSource: sl()));
  sl.registerLazySingleton<ProjectRepository>(() => ProjectRepositoryImpl(remoteDataSource: sl()));
  sl.registerLazySingleton<DataQualityRepository>(() => DataQualityRepositoryImpl(remoteDataSource: sl()));
  sl.registerLazySingleton<AnalysisRepository>(() => AnalysisRepositoryImpl(remoteDataSource: sl()));
  sl.registerLazySingleton<PredictionRepository>(() => PredictionRepositoryImpl(remoteDataSource: sl()));
  sl.registerLazySingleton<SavedProjectsRepository>(() => SavedProjectsRepositoryImpl(remoteDataSource: sl()));

  // Use Cases
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => RegisterUseCase(sl()));
  sl.registerLazySingleton(() => GetMetaUseCase(sl()));
  sl.registerLazySingleton(() => CreateProjectUseCase(sl()));
  sl.registerLazySingleton(() => PatchProjectStepUseCase(sl()));
  sl.registerLazySingleton(() => GetDataQualityUseCase(sl()));
  sl.registerLazySingleton(() => AnalyzeProjectUseCase(sl()));
  sl.registerLazySingleton(() => GetReportUseCase(sl()));
  sl.registerLazySingleton(() => GetSavedProjectsUseCase(sl()));
  sl.registerLazySingleton(() => DeleteProjectUseCase(sl()));

  // Cubits & Blocs
  sl.registerFactory(() => AuthCubit(authRepository: sl()));
  sl.registerFactory(() => LoginCubit(authRepository: sl()));
  sl.registerFactory(() => SignUpCubit(authRepository: sl()));
  sl.registerFactory(() => MetaCubit(getMetaUseCase: sl()));
  sl.registerFactory(() => PlanYourProjectCubit(createProjectUseCase: sl(), patchProjectStepUseCase: sl()));
  sl.registerFactory(() => DataQualityCubit(getDataQualityUseCase: sl()));
  sl.registerFactory(() => AnalysisCubit(analyzeProjectUseCase: sl(), getReportUseCase: sl()));
  sl.registerFactory(() => AnalysisBloc(predictionRepository: sl()));
  sl.registerFactory(() => SavedProjectsCubit(getSavedProjectsUseCase: sl(), deleteProjectUseCase: sl()));
  sl.registerLazySingleton(() => ThemeCubit());
}
