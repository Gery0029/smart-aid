class HealthTips {
  static const List<Map<String, String>> tips = [
    {
      'title': 'Stay Hydrated',
      'tip': 'Drink at least 8 glasses of water daily. Dehydration causes fatigue, headaches, and poor concentration — especially during long study sessions.',
    },
    {
      'title': 'Sleep 7–9 Hours',
      'tip': 'Aim for 7–9 hours of sleep each night. Sleep is when your brain consolidates memories and your body repairs itself. Avoid screens an hour before bed.',
    },
    {
      'title': 'Eat Breakfast',
      'tip': 'Never skip breakfast. A balanced morning meal boosts concentration and helps maintain steady energy throughout the day.',
    },
    {
      'title': 'Move Every Hour',
      'tip': 'Stand up and stretch for 2 minutes every hour. Sitting for long periods increases the risk of heart disease and back pain.',
    },
    {
      'title': 'Wash Your Hands',
      'tip': 'Wash hands for at least 20 seconds with soap and water. Hand hygiene is the single most effective way to prevent the spread of infections.',
    },
    {
      'title': 'Eat More Vegetables',
      'tip': 'Aim for 5 servings of fruit and vegetables a day. They provide fibre, vitamins, and antioxidants that protect your body from disease.',
    },
    {
      'title': 'Limit Sugary Drinks',
      'tip': 'Replace soda with water or unsweetened tea. Sugary drinks are a leading source of hidden calories and increase the risk of diabetes.',
    },
    {
      'title': 'Manage Stress',
      'tip': 'Practice deep breathing for 5 minutes when stressed. Try the 4-7-8 method: inhale 4s, hold 7s, exhale 8s.',
    },
    {
      'title': 'Wear Sunscreen',
      'tip': 'Apply SPF 30+ sunscreen before going outside. UV damage accumulates over time and increases skin cancer risk.',
    },
    {
      'title': 'Check Your Posture',
      'tip': 'Keep screens at eye level and your back straight. Poor posture causes neck, shoulder, and lower back pain over time.',
    },
    {
      'title': 'Don\'t Skip Meals',
      'tip': 'Skipping meals slows your metabolism and leads to overeating later. Eat 3 balanced meals and 1–2 healthy snacks daily.',
    },
    {
      'title': 'Get Vitamin D',
      'tip': 'Spend 15 minutes in morning sunlight daily. Vitamin D supports bone health, immunity, and mood.',
    },
    {
      'title': 'Limit Screen Time',
      'tip': 'Follow the 20-20-20 rule: every 20 minutes, look at something 20 feet away for 20 seconds to reduce eye strain.',
    },
    {
      'title': 'Exercise Regularly',
      'tip': 'Get at least 150 minutes of moderate exercise per week. Walking, cycling, or dancing all count.',
    },
    {
      'title': 'Avoid Smoking',
      'tip': 'There is no safe amount of smoking. If you smoke, seek support to quit — your lungs begin healing within weeks.',
    },
    {
      'title': 'Limit Alcohol',
      'tip': 'Alcohol disrupts sleep, harms the liver, and increases cancer risk. If you drink, do so in moderation.',
    },
    {
      'title': 'Eat More Fibre',
      'tip': 'Include beans, oats, and whole grains in your diet. Fibre supports digestion and keeps you full longer.',
    },
    {
      'title': 'Take Study Breaks',
      'tip': 'Use the Pomodoro technique: 25 minutes focused study, 5 minutes break. Your brain retains more with rest.',
    },
    {
      'title': 'Stay Socially Connected',
      'tip': 'Regular contact with friends and family improves mental health and increases lifespan. Reach out to someone today.',
    },
    {
      'title': 'Brush Twice a Day',
      'tip': 'Brush for 2 minutes, morning and night. Floss daily. Good oral health is linked to heart health.',
    },
    {
      'title': 'Know Your Numbers',
      'tip': 'Check your blood pressure and blood sugar yearly. Early detection prevents serious complications.',
    },
    {
      'title': 'Cook at Home',
      'tip': 'Home-cooked meals are usually lower in salt, sugar, and unhealthy fats than restaurant food.',
    },
    {
      'title': 'Wear a Helmet',
      'tip': 'Always wear a helmet when cycling or riding a motorcycle. Head injuries are the leading cause of death in young adults.',
    },
    {
      'title': 'Practice Safe Sex',
      'tip': 'Use protection and get tested regularly. Many STIs have no symptoms but can cause serious long-term harm.',
    },
    {
      'title': 'Get Vaccinated',
      'tip': 'Keep your vaccinations up to date. Vaccines prevent diseases that were once leading causes of death.',
    },
    {
      'title': 'Eat Iron-Rich Foods',
      'tip': 'Include lean meat, beans, and leafy greens in your diet. Iron prevents anaemia, especially in young women.',
    },
    {
      'title': 'Don\'t Ignore Pain',
      'tip': 'Persistent pain is your body\'s warning signal. If something hurts for more than a few days, see a doctor.',
    },
    {
      'title': 'Keep a Health Journal',
      'tip': 'Track your symptoms, mood, and habits. Patterns become visible over time — and help doctors diagnose faster.',
    },
    {
      'title': 'Laugh Often',
      'tip': 'Laughter reduces stress hormones and boosts immunity. Watch something funny or spend time with people who make you smile.',
    },
    {
      'title': 'Stay Informed',
      'tip': 'Use trusted sources for health information — WHO, your campus clinic, or your doctor. Not every viral post is true.',
    },
  ];

  /// Returns a tip based on the day of the year (consistent per day)
  static Map<String, String> getTodayTip() {
    final dayOfYear = DateTime.now()
        .difference(DateTime(DateTime.now().year, 1, 1))
        .inDays;
    return tips[dayOfYear % tips.length];
  }
}
