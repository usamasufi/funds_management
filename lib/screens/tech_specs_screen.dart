import 'package:material_ui/material_ui.dart';

class TechSpecsScreen extends StatelessWidget {
  const TechSpecsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Technical Documentation",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),

            _buildSectionTitle("Database Schema"),
            _buildCodeBlock("""
Table: Donations
- id (PK)
- amount (Decimal)
- purpose (String)
- method (Enum)
- donor_name (String)

Table: Expenses
- id (PK)
- amount (Decimal)
- category (String)
- paid_to (String)
"""),
            SizedBox(height: 20),

            _buildSectionTitle("Payment Security"),
            Text(
              "All transactions utilize JWT-based tokens and HTTPS. JazzCash/Easypaisa payments use HMAC-SHA256 hash verification with Merchant Secret Keys.",
            ),

            SizedBox(height: 20),
            _buildSectionTitle("API Endpoints"),
            _buildCodeBlock("""
POST /api/donations
GET  /api/reports/daily
POST /api/expense (Admin Only)
"""),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Color(0xff065f46),
      ),
    );
  }

  Widget _buildCodeBlock(String text) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.greenAccent,
          fontFamily: 'monospace',
          fontSize: 12,
        ),
      ),
    );
  }
}
