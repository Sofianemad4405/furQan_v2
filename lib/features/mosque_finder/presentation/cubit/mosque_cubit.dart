import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:furqan/features/mosque_finder/data/repositories/mosque_repository.dart';
import 'package:furqan/features/mosque_finder/domain/entities/mosque.dart';

part 'mosque_state.dart';

class MosqueCubit extends Cubit<MosqueState> {
  final MosqueRepository repository;

  MosqueCubit(this.repository) : super(MosqueInitial());

  Future<void> findMosques() async {
    emit(MosqueLoading());

    try {
      // 1. Check Service
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        emit(MosqueError('mosque_error_service_disabled'));
        return;
      }

      // 2. Check Permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          emit(
            MosqueError(
              'mosque_error_permission_denied',
              isPermissionError: true,
            ),
          );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        emit(
          MosqueError(
            'mosque_error_permission_permanent',
            isPermissionError: true,
          ),
        );
        return;
      }

      // 3. Get Position
      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      // 4. Fetch Mosques
      final mosques = await repository.getNearestMosques(
        position.latitude,
        position.longitude,
      );

      emit(MosqueLoaded(mosques, position.latitude, position.longitude));
    } on Exception catch (e) {
      final msg = e.toString();
      if (msg.contains('SocketException') ||
          msg.contains('ClientException') ||
          msg.contains('TimeoutException') ||
          msg.contains('HandshakeException')) {
        emit(MosqueError('mosque_error_network'));
      } else if (msg.contains('LocationServiceDisabledException')) {
        emit(MosqueError('mosque_error_service_disabled'));
      } else {
        emit(MosqueError('mosque_error_general'));
      }
    } catch (e) {
      emit(MosqueError('mosque_error_general'));
    }
  }
}
