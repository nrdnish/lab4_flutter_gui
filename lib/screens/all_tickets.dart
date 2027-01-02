import 'package:flutter/material.dart';
import '../base/res/styles/app_styles.dart';
import '../base/utils/app_json.dart';
import '../base/widgets/ticket_view.dart';
import 'ticket/ticket_screen.dart';

void openTicket(BuildContext context, int index) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const TicketScreen(),
      settings: RouteSettings(arguments: {"index": index}),
    ),
  );
}

class AllTickets extends StatelessWidget {
  final String from;
  final String to;
  final String query;

  const AllTickets({super.key, this.from = '', this.to = '', this.query = ''});

  bool _matches(dynamic place, String search) {
    final text = '${place['code']} ${place['name']}'.toLowerCase();
    return text.contains(search.trim().toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    final results = [
      for (var i = 0; i < ticketList.length; i++)
        if (_matches(ticketList[i]['from'], from) &&
            _matches(ticketList[i]['to'], to) &&
            (_matches(ticketList[i]['from'], query) ||
                _matches(ticketList[i]['to'], query)))
          i,
    ];

    final searching = '$from$to$query'.isNotEmpty;

    return Scaffold(
      backgroundColor: AppStyles.bgColor,
      appBar: AppBar(
        title: Text(searching ? "Results" : "All Tickets"),
        backgroundColor: AppStyles.bgColor,
      ),
      body: results.isEmpty
          ? const Center(child: Text("No tickets found"))
          : ListView(
        padding: const EdgeInsets.symmetric(vertical: 10),
        children: [
          for (final index in results)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(left: 16, bottom: 20),
                child: GestureDetector(
                  onTap: () => openTicket(context, index),
                  child: TicketView(ticket: ticketList[index]),
                ),
              ),
            ),
        ],
      ),
    );
  }
}