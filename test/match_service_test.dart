import 'package:flutter_test/flutter_test.dart';
import 'package:playconnect/services/match_service.dart';

void main() {
  group('MatchService Unit Tests', () {
    late MatchService matchService;

    setUp(() {
      matchService = MatchService();
    });

    test('Successful match creation and creator auto-registration', () {
      final result = matchService.createMatch(
        title: 'Friday 5v5 Futsal',
        sport: 'Football',
        location: 'Apex Arena, Koramangala',
        date: DateTime.now().add(const Duration(days: 1)),
        time: '07:00 PM',
        totalPlayersRequired: 10,
        creatorId: 'user_host_1',
        creatorName: 'Aarav Patel',
      );

      expect(result.success, isTrue);
      expect(result.match, isNotNull);
      final match = result.match!;
      expect(match.title, equals('Friday 5v5 Futsal'));
      expect(match.sport, equals('Football'));
      expect(match.totalPlayersRequired, equals(10));
      expect(match.creatorId, equals('user_host_1'));
      // Creator must automatically be in participants list
      expect(match.participantIds, contains('user_host_1'));
      expect(match.playersJoined, equals(1));
      expect(match.remainingPlaces, equals(9));
      expect(match.isOpen, isTrue);
    });

    test('Successful match joining by new player', () {
      final createRes = matchService.createMatch(
        title: 'Cricket Box League',
        sport: 'Cricket',
        location: 'Stride Pitch, HSR',
        date: DateTime.now().add(const Duration(days: 2)),
        time: '08:00 PM',
        totalPlayersRequired: 4,
        creatorId: 'user_host_1',
        creatorName: 'Host Player',
      );

      final matchId = createRes.match!.id;

      final joinRes = matchService.joinMatch(
        matchId: matchId,
        userId: 'user_player_2',
        userName: 'Rohan Gupta',
      );

      expect(joinRes.success, isTrue);
      expect(joinRes.match!.playersJoined, equals(2));
      expect(joinRes.match!.remainingPlaces, equals(2));
      expect(joinRes.match!.isParticipant('user_player_2'), isTrue);
    });

    test('Duplicate participation prevention (user cannot join twice)', () {
      final createRes = matchService.createMatch(
        title: 'Weekend Kickoff',
        sport: 'Football',
        location: 'Kickoff Park',
        date: DateTime.now().add(const Duration(days: 1)),
        time: '06:00 PM',
        totalPlayersRequired: 6,
        creatorId: 'user_host_1',
        creatorName: 'Host Player',
      );

      final matchId = createRes.match!.id;

      // Creator is already registered, trying to join again must fail
      final duplicateHostJoin = matchService.joinMatch(
        matchId: matchId,
        userId: 'user_host_1',
        userName: 'Host Player',
      );
      expect(duplicateHostJoin.success, isFalse);
      expect(duplicateHostJoin.message, contains('already joined'));

      // Player 2 joins once
      final firstJoin = matchService.joinMatch(
        matchId: matchId,
        userId: 'user_player_2',
        userName: 'Player 2',
      );
      expect(firstJoin.success, isTrue);

      // Player 2 attempts to join again
      final secondJoin = matchService.joinMatch(
        matchId: matchId,
        userId: 'user_player_2',
        userName: 'Player 2',
      );
      expect(secondJoin.success, isFalse);
      expect(secondJoin.message, contains('already joined'));
    });

    test('Full-match restriction prevents exceeding total capacity', () {
      // Create match for 2 players
      final createRes = matchService.createMatch(
        title: '1v1 Practice Match',
        sport: 'Football',
        location: 'Urban Play Arena',
        date: DateTime.now().add(const Duration(days: 1)),
        time: '05:00 PM',
        totalPlayersRequired: 2,
        creatorId: 'user_host_1',
        creatorName: 'Host Player',
      );

      final matchId = createRes.match!.id;

      // Player 2 joins (match becomes full: 2/2)
      final secondJoin = matchService.joinMatch(
        matchId: matchId,
        userId: 'user_player_2',
        userName: 'Player 2',
      );
      expect(secondJoin.success, isTrue);
      expect(secondJoin.match!.isFull, isTrue);
      expect(secondJoin.match!.status, equals('Full'));

      // Third player tries to join
      final thirdJoin = matchService.joinMatch(
        matchId: matchId,
        userId: 'user_player_3',
        userName: 'Player 3',
      );
      expect(thirdJoin.success, isFalse);
      expect(thirdJoin.message, contains('full capacity'));
    });

    test('Leaving match updates roster and re-opens full match', () {
      final createRes = matchService.createMatch(
        title: '2-Player Futsal Duel',
        sport: 'Football',
        location: 'Kickoff Park',
        date: DateTime.now().add(const Duration(days: 1)),
        time: '06:00 PM',
        totalPlayersRequired: 2,
        creatorId: 'user_host_1',
        creatorName: 'Host Player',
      );

      final matchId = createRes.match!.id;

      // Join player 2 to make it full
      matchService.joinMatch(
        matchId: matchId,
        userId: 'user_player_2',
        userName: 'Player 2',
      );

      expect(matchService.getAllMatches().first.isFull, isTrue);

      // Player 2 leaves match
      final leaveRes = matchService.leaveMatch(
        matchId: matchId,
        userId: 'user_player_2',
      );

      expect(leaveRes.success, isTrue);
      expect(leaveRes.match!.playersJoined, equals(1));
      expect(leaveRes.match!.remainingPlaces, equals(1));
      expect(leaveRes.match!.isOpen, isTrue);
      expect(leaveRes.match!.isParticipant('user_player_2'), isFalse);
    });
  });
}
