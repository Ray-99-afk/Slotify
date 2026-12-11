import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ComplaintsScreen extends StatefulWidget {
  const ComplaintsScreen({super.key});

  @override
  State<ComplaintsScreen> createState() => _ComplaintsScreenState();
}

class _ComplaintsScreenState extends State<ComplaintsScreen> {
  String _selectedFilter = 'All';
  final List<String> _filters = ['All', 'Open', 'In Progress', 'Resolved'];

  late List<Map<String, dynamic>> _tickets;

  @override
  void initState() {
    super.initState();
    _tickets = [
      {
        'id': '1042',
        'subject': 'Shop cancelled my booking last minute',
        'user': 'Alex Johnson',
        'role': 'Customer',
        'status': 'Open',
        'message':
            'I booked a haircut at Fresh Cuts and they cancelled 5 minutes before I arrived. I want a refund on my platform fee.',
        'date': 'Today, 10:30 AM',
        'replies': <Map<String, String>>[],
      },
      {
        'id': '1041',
        'subject': 'Cannot add new staff member',
        'user': 'Emma Wilson',
        'role': 'Shopkeeper',
        'status': 'In Progress',
        'message':
            'The app crashes every time I try to upload a photo for my new staff member. Please help.',
        'date': 'Yesterday, 04:15 PM',
        'replies': [
          {
            'sender': 'Admin',
            'text':
                'Hi Emma, we are looking into this crash. Could you let us know what phone model you are using?',
            'time': 'Yesterday, 05:00 PM'
          },
          {
            'sender': 'Emma Wilson',
            'text': 'I am using an iPhone 13 Pro.',
            'time': 'Yesterday, 05:10 PM'
          },
        ],
      },
      {
        'id': '1039',
        'subject': 'Payment failed but money deducted',
        'user': 'David Brown',
        'role': 'Customer',
        'status': 'Resolved',
        'message':
            'My UPI payment failed on the app screen but my bank shows the money was deducted. Booking #88392.',
        'date': 'Sept 15, 09:00 AM',
        'replies': [
          {
            'sender': 'Admin',
            'text':
                'Hi David, the transaction was reversed by the payment gateway. It should reflect in your account within 24 hours.',
            'time': 'Sept 15, 10:00 AM'
          },
        ],
      },
    ];
  }

  void _updateTicketStatus(String id, String newStatus) {
    setState(() {
      final index = _tickets.indexWhere((t) => t['id'] == id);
      if (index != -1) {
        _tickets[index]['status'] = newStatus;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Ticket #$id marked as $newStatus'),
        backgroundColor: const Color(0xFF10B981),
      ),
    );
  }

  void _addReply(String id, String text) {
    setState(() {
      final index = _tickets.indexWhere((t) => t['id'] == id);
      if (index != -1) {
        final timeString = DateFormat('MMM d, hh:mm a').format(DateTime.now());
        _tickets[index]['replies'].add({
          'sender': 'Admin',
          'text': text,
          'time': timeString,
        });
        if (_tickets[index]['status'] == 'Open') {
          _tickets[index]['status'] = 'In Progress';
        }
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Reply sent successfully!'),
        backgroundColor: Color(0xFF3B82F6),
      ),
    );
  }

  void _showTicketDetails(BuildContext context, Map<String, dynamic> ticket) {
    final TextEditingController replyController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            // Find current ticket state to ensure replies show up instantly
            final currentTicket = _tickets.firstWhere((t) => t['id'] == ticket['id']);
            final List<dynamic> replies = currentTicket['replies'] ?? [];

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
                  child: Container(
                    height: MediaQuery.of(context).size.height * 0.85,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Ticket #${currentTicket['id']}',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            _buildStatusBadge(currentTicket['status']!),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Subject: ${currentTicket['subject']}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'From: ${currentTicket['user']} (${currentTicket['role']})',
                          style: const TextStyle(fontSize: 14),
                        ),
                        const SizedBox(height: 24),
                        
                        // Scrollable Messages Area
                        Expanded(
                          child: ListView(
                            children: [
                              const Text('Original Message:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
                                  ),
                                ),
                                child: Text(
                                  currentTicket['message']!,
                                  style: const TextStyle(fontSize: 14, height: 1.5),
                                ),
                              ),
                              if (replies.isNotEmpty) ...[
                                const SizedBox(height: 24),
                                const Text('Replies:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                ...replies.map((reply) {
                                  final isAdmin = reply['sender'] == 'Admin';
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: isAdmin 
                                          ? const Color(0xFF3B82F6).withOpacity(0.1) 
                                          : Theme.of(context).colorScheme.onSurface.withOpacity(0.05),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: isAdmin 
                                            ? const Color(0xFF3B82F6).withOpacity(0.3) 
                                            : Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              reply['sender'],
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                                color: isAdmin ? const Color(0xFF3B82F6) : null,
                                              ),
                                            ),
                                            Text(
                                              reply['time'],
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          reply['text'],
                                          style: const TextStyle(fontSize: 13, height: 1.4),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ],
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 16),
                        
                        if (currentTicket['status'] != 'Resolved') ...[
                          TextField(
                            controller: replyController,
                            maxLines: 3,
                            style: const TextStyle(),
                            decoration: InputDecoration(
                              hintText: 'Type your reply...',
                              hintStyle: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                              ),
                              filled: true,
                              fillColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.05),
                              border: const OutlineInputBorder(
                                borderRadius: BorderRadius.all(Radius.circular(12)),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    if (replyController.text.trim().isNotEmpty) {
                                      _addReply(currentTicket['id'], replyController.text.trim());
                                      replyController.clear();
                                      setModalState(() {}); // Refresh modal UI
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF3B82F6),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text(
                                    'SEND REPLY',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.1,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    _updateTicketStatus(currentTicket['id'], 'Resolved');
                                    Navigator.pop(context);
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFF10B981),
                                    side: const BorderSide(color: Color(0xFF10B981)),
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text(
                                    'MARK RESOLVED',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.1,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ] else
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Theme.of(context).colorScheme.onSurface,
                                side: BorderSide(
                                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'CLOSE',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.1,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }
        );
      },
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    if (status == 'Open') {
      color = Colors.redAccent;
    } else if (status == 'In Progress') {
      color = Colors.orange;
    } else {
      color = const Color(0xFF10B981); // Resolved
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredTickets = _selectedFilter == 'All' 
        ? _tickets 
        : _tickets.where((t) => t['status'] == _selectedFilter).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Support'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topLeft,
            radius: 1.5,
            colors: [
              Theme.of(context).colorScheme.surface,
              Theme.of(context).scaffoldBackgroundColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Filter Tabs
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: _filters.map((filter) {
                    final isSelected = _selectedFilter == filter;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(
                          filter,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() {
                              _selectedFilter = filter;
                            });
                          }
                        },
                        selectedColor: const Color(0xFF3B82F6),
                        backgroundColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.05),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide.none,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              
              // Ticket List with smooth transitions
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: ListView.builder(
                    key: ValueKey<String>('ticket_list_$_selectedFilter'),
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredTickets.length,
                    itemBuilder: (context, index) {
                      final ticket = filteredTickets[index];
                      return InkWell(
                        onTap: () => _showTicketDetails(context, ticket),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Ticket #${ticket['id']}',
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                        Text(
                                          ticket['date'] as String,
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      ticket['subject'] as String,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              ticket['role'] == 'Shopkeeper'
                                                  ? Icons.storefront
                                                  : Icons.person,
                                              size: 16,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              ticket['user'] as String,
                                              style: const TextStyle(fontSize: 14),
                                            ),
                                          ],
                                        ),
                                        _buildStatusBadge(ticket['status'] as String),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
