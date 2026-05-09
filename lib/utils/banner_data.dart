import 'dart:math';

class BannerData {
  static const List<String> loginThoughts = [
    "Every day is a new opportunity to grow.",
    "Small steps lead to big achievements.",
    "Consistency beats motivation.",
    "Your effort today builds your future.",
    "Discipline is choosing what you want most.",
    "Progress, not perfection.",
    "Hard work never goes unnoticed.",
    "Stay focused and keep moving.",
    "Believe in the process.",
    "Success starts with self-belief.",
    "Do something today your future self will thank you for.",
    "Your dedication defines your success.",
    "One task at a time, one day at a time.",
    "Dream big, work smart.",
    "Your mindset shapes your results.",
    "Push yourself beyond comfort.",
    "Stay patient and persistent.",
    "Effort creates excellence.",
    "Success is built daily.",
    "Your work matters.",
    "Make today count.",
    "Stay committed to your goals.",
    "Focus on progress.",
    "Growth comes from consistency.",
    "Never stop improving.",
    "Work with purpose.",
    "Your journey is unique.",
    "Stay hungry for success.",
    "Build habits, not excuses.",
    "Finish strong.",
  ];

  static const List<String> logoutReminders = [
    "Aaj ka kaam khatam, dimag ab vacation mode mein.",
    "Office ka kaam complete, ab ghar ka Wi-Fi connect karo.",
    "Mehnat ho gayi, ab chai ka time hai.",
    "Aaj bhi kaam se jeet gaye, kal phir milenge.",
    "Laptop band, zindagi shuru.",
    "Aaj ka target complete, sofa aapka intezaar kar raha hai.",
    "Kaam done, ab bina notification ke jeeyo.",
    "Office ka kaam yahin chhodo, ghar sirf sukoon le jao.",
    "Emails bhej diye, muskaan free mein le jao.",
    "Aaj ka pressure kal ke liye save ho gaya.",
    "Boss khush, kaam khatam, din safal.",
    "Aaj bhi kaam sambhal liya—hero moment!",
    "Shift khatam, Netflix ready.",
    "Kaam complete, ab chai-biscuit mode on.",
    "Aaj ka struggle officially over.",
    "Office ka kaam yahin rukta hai, life aage badhti hai.",
    "Aaj ka din productive tha—ab aaram bhi zaroori hai.",
    "Kaam se logout, smile se login.",
    "Target complete, tension delete.",
    "Aaj ke kaam ko full stop lagao.",
    "Kaam ki file band, dil halka.",
    "Office se bahar, khushi ke andar.",
    "Aaj bhi kaam ho gaya—yeh bhi ek achievement hai.",
    "Kaam khatam, ab ghar ki attendance lagao.",
    "Office hours over, personal time activated.",
    "Aaj ka kaam kal ki tension nahi banega.",
    "Mehnat ho gayi, ab muskurana allowed hai.",
    "Aaj bhi time pe logout—record ban raha hai!",
    "Kaam yahin chhodo, smile saath le jao.",
    "Din khatam, sukoon shuru.",
  ];

  static String getRandomLoginThought() {
    return loginThoughts[Random().nextInt(loginThoughts.length)];
  }

  static String getRandomLogoutReminder() {
    return logoutReminders[Random().nextInt(logoutReminders.length)];
  }
}
