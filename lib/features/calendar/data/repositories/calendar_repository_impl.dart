import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/event.dart';
import '../../domain/repositories/calendar_repository.dart';
import '../datasources/event_local_datasource.dart';
import '../datasources/event_remote_datasource.dart';

class CalendarRepositoryImpl implements CalendarRepository {
  final EventLocalDatasource localDatasource;
  final EventRemoteDatasource remoteDatasource;

  CalendarRepositoryImpl({
    required this.localDatasource,
    required this.remoteDatasource,
  });

  @override
  Future<Either<Failure, List<Event>>> getEvents() async {
    try {
      final events = await localDatasource.getEvents();
      return Right(events);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Event>>> getEventsByDate(DateTime date) async {
    try {
      final events = await localDatasource.getEventsByDate(date);
      return Right(events);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Event>> createEvent(Event event) async {
    try {
      await localDatasource.insertEvent(event);
      return Right(event);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Event>> updateEvent(Event event) async {
    try {
      await localDatasource.updateEvent(event);
      return Right(event);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteEvent(String id) async {
    try {
      await localDatasource.deleteEvent(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> syncEvents() async {
    try {
      final unsyncedEvents = await localDatasource.getUnsyncedEvents();
      for (final event in unsyncedEvents) {
        await remoteDatasource.createRemoteEvent(event);
        await localDatasource.updateEvent(event.copyWith(isSynced: true));
      }
      return const Right(null);
    } catch (e) {
      return Left(SyncFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Event>>> getGoogleCalendarEvents() async {
    return const Right([]);
  }

  @override
  Future<Either<Failure, List<Event>>> getAppleCalendarEvents() async {
    return const Right([]);
  }
}
