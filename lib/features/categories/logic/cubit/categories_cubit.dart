import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zalabia_house/core/errors/app_exception.dart';
import 'package:zalabia_house/features/categories/data/repositories/categories_repository.dart';
import 'package:zalabia_house/features/categories/logic/cubit/categories_state.dart';

class CategoriesCubit extends Cubit<CategoriesState> {
  final CategoriesRepository _repository;

  CategoriesCubit(this._repository) : super(const CategoriesInitial());

  Future<void> getCategories() async {
    emit(const CategoriesLoading());

    try {
      final categories = await _repository.getCategories();

      emit(CategoriesSuccess(categories));
    } on AppException catch (error) {
      emit(CategoriesError(error.message));
    } catch (_) {
      emit(const CategoriesError('حدث خطأ غير متوقع. يرجى المحاولة مجدداً.'));
    }
  }
}
