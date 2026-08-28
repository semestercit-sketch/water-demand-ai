import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/input_card.dart';
import '../widgets/prediction_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController populationController = TextEditingController();
  final TextEditingController temperatureController = TextEditingController();
  final TextEditingController rainfallController = TextEditingController();
  final TextEditingController humidityController = TextEditingController();

  String selectedDay = 'Monday';
  bool isLoading = false;
  PredictionResult? lastResult;
  List<Map<String, dynamic>> predictionHistory = [];

  final List<String> days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday'
  ];

  @override
  void initState() {
    super.initState();
    // Load sample values for demo
    populationController.text = '906500';
    temperatureController.text = '35';
    rainfallController.text = '5';
    humidityController.text = '65';
  }

  Future<void> _makePrediction() async {
    // Validate inputs
    if (populationController.text.isEmpty ||
        temperatureController.text.isEmpty ||
        rainfallController.text.isEmpty ||
        humidityController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid values.')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final population = int.parse(populationController.text);
      final temperature = double.parse(temperatureController.text);
      final rainfall = double.parse(rainfallController.text);
      final humidity = double.parse(humidityController.text);

      final result = await ApiService.predict(
        population: population,
        temperature: temperature,
        rainfall: rainfall,
        humidity: humidity,
        day: selectedDay,
      );

      setState(() {
        lastResult = result;
        isLoading = false;

        if (result.success) {
          // Add to history
          predictionHistory.insert(0, {
            'timestamp': DateTime.now(),
            'population': population,
            'temperature': temperature,
            'rainfall': rainfall,
            'humidity': humidity,
            'day': selectedDay,
            'prediction': result.predictedWaterDemand,
          });

          if (predictionHistory.length > 10) {
            predictionHistory.removeLast();
          }
        }
      });

      if (!result.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.error ?? 'Unknown error')),
        );
      }
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter valid values: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Water Demand AI'),
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isMobile ? double.infinity : 600,
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Center(
                    child: Column(
                      children: [
                        const SizedBox(height: 16),
                        const Text(
                          'AI Water Demand Forecasting',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Tambaram, Chennai',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Predict urban water demand using population and environmental factors.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),

                  // Input cards
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Input Parameters',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          InputCard(
                            label: 'Population',
                            hint: '906500',
                            controller: populationController,
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 12),
                          InputCard(
                            label: 'Temperature (°C)',
                            hint: '35',
                            controller: temperatureController,
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 12),
                          InputCard(
                            label: 'Rainfall (mm)',
                            hint: '5',
                            controller: rainfallController,
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 12),
                          InputCard(
                            label: 'Humidity (%)',
                            hint: '65',
                            controller: humidityController,
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Day of Week',
                                style: TextStyle(fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 8),
                              DropdownButton<String>(
                                value: selectedDay,
                                isExpanded: true,
                                items: days
                                    .map((day) => DropdownMenuItem(
                                          value: day,
                                          child: Text(day),
                                        ))
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() => selectedDay = value);
                                  }
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: isLoading ? null : _makePrediction,
                              child: isLoading
                                  ? const SizedBox(
                                      height: 24,
                                      width: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text(
                                      'PREDICT WATER DEMAND',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Result card
                  if (lastResult != null)
                    PredictionCard(result: lastResult!),

                  const SizedBox(height: 32),

                  // Info section
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Project Information',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildInfoRow('AI Model', 'Machine Learning Regression'),
                          _buildInfoRow('Target', 'Water Demand'),
                          _buildInfoRow('Unit', 'MLD (Million Litres per Day)'),
                          _buildInfoRow('Location', 'Tambaram, Chennai'),
                          _buildInfoRow('Inputs', 'Population + Weather + Day'),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // About section
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'About This Project',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'This application uses machine learning to forecast urban water demand based on population and environmental conditions. The system can support water-supply planning, resource allocation, and smart urban water management.',
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // History section
                  if (predictionHistory.isNotEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Prediction History',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: predictionHistory.length,
                              itemBuilder: (context, index) {
                                final item = predictionHistory[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12.0),
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: Colors.grey.shade300,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              item['day'],
                                              style:
                                                  const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text(
                                              '${item['prediction']?.toStringAsFixed(2)} MLD',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: Colors.blue,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Pop: ${item['population']}, Temp: ${item['temperature']}°C, Rain: ${item['rainfall']}mm, Humidity: ${item['humidity']}%',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    populationController.dispose();
    temperatureController.dispose();
    rainfallController.dispose();
    humidityController.dispose();
    super.dispose();
  }
}
