import 'package:get/get.dart';
import '../pages/splash.dart';
import '../pages/search.dart';
import '../pages/result.dart';
import '../pages/booking.dart';
import '../pages/ticket.dart';

class AppRoutes {
  static const splash = '/';
  static const search = '/search';
  static const searchResult = '/search-result';
  static const bookingDetail = '/booking-detail';
  static const myTickets = '/my-tickets';

  static final routes = [
    GetPage(name: splash, page: () => const SplashPage()),
    GetPage(name: search, page: () => const SearchPage()),
    GetPage(name: searchResult, page: () => const SearchResultPage()),
    GetPage(name: bookingDetail, page: () => const BookingDetailPage()),
    GetPage(name: myTickets, page: () => const MyTicketsPage()),
  ];
}
