import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

/// TESTING ONLY: adds realistic dummy patients (Indian kids, age 1-16)
/// with 1-3 visits each. Every dummy record has `isDummy: true`
/// so it can be deleted later with SeedData.deleteDummyPatients().
class _Condition {
  final String diagnosis;
  final String medications;
  final int minAge;
  final int maxAge;
  final bool fever;
  final String advice;
  const _Condition(this.diagnosis, this.medications, this.minAge, this.maxAge,
      {this.fever = false, this.advice = ''});
}

const List<_Condition> _conditions = [
  _Condition(
    'Acute upper respiratory tract infection (viral cold)',
    '1) Syrup Paracetamol 5 ml SOS for fever (max 4 times/day)\n'
        '2) Saline nasal drops, 2 drops each nostril 3 times/day x 3 days\n'
        '3) Plenty of warm fluids',
    1, 16,
    fever: true,
    advice: 'Return if fever lasts more than 3 days or breathing becomes fast.',
  ),
  _Condition(
    'Acute gastroenteritis with mild dehydration',
    '1) ORS solution after every loose stool\n'
        '2) Zinc dispersible tablet 20 mg once daily x 14 days\n'
        '3) Probiotic sachet once daily x 5 days',
    1, 10,
    advice: 'Continue breastfeeding/normal diet. Boil drinking water. '
        'Wash hands with soap.',
  ),
  _Condition(
    'Iron deficiency anaemia (Hb 8.4 g/dL)',
    '1) Syrup Ferrous Ascorbate 3 ml once daily x 3 months\n'
        '2) Tablet Albendazole 400 mg single dose (deworming)\n'
        '3) Folic acid tablet 5 mg once daily x 1 month',
    2, 16,
    advice: 'Add jaggery, green leafy vegetables, dal, eggs. Repeat Hb after 1 month.',
  ),
  _Condition(
    'Moderate acute malnutrition (underweight, weight-for-age below -2 SD)',
    '1) Multivitamin syrup 5 ml once daily x 1 month\n'
        '2) Zinc syrup 10 mg once daily x 2 weeks\n'
        '3) Referred to Anganwadi for take-home ration',
    1, 8,
    advice: 'Energy-dense home foods 5-6 times/day. Weigh again in 2 weeks.',
  ),
  _Condition(
    'Intestinal worm infestation (helminthiasis)',
    '1) Tablet Albendazole 400 mg chewed, single dose; repeat after 2 weeks\n'
        '2) Syrup Multivitamin 5 ml once daily x 2 weeks',
    3, 14,
    advice: 'Trim nails, wash hands before eating, wear footwear outdoors.',
  ),
  _Condition(
    'Bronchial asthma, mild persistent',
    '1) Inhaler Salbutamol 100 mcg - 2 puffs with spacer when wheezing\n'
        '2) Tablet Montelukast 5 mg at bedtime x 1 month\n'
        '3) Avoid dust, smoke and cold drinks',
    6, 16,
    advice: 'Keep inhaler with child at all times. Review in 1 month.',
  ),
  _Condition(
    'Community-acquired pneumonia',
    '1) Syrup Amoxicillin 250 mg/5 ml - 7.5 ml three times/day x 5 days\n'
        '2) Syrup Paracetamol 5 ml SOS for fever\n'
        '3) Plenty of fluids, continue feeding',
    1, 10,
    fever: true,
    advice: 'Urgent review if breathing becomes difficult or child refuses feeds.',
  ),
  _Condition(
    'Acute tonsillitis',
    '1) Syrup Amoxicillin 250 mg/5 ml - 10 ml twice/day x 5 days\n'
        '2) Syrup Paracetamol 10 ml SOS for fever/pain\n'
        '3) Warm salt-water gargles 3 times/day',
    4, 16,
    fever: true,
    advice: 'Soft food, avoid cold drinks. Complete the full antibiotic course.',
  ),
  _Condition(
    'Scabies',
    '1) Permethrin 5% cream - apply neck down at night, wash off after 8-10 hours; '
        'repeat after 7 days\n'
        '2) Syrup Cetirizine 5 ml at bedtime x 5 days\n'
        '3) All family members to be treated together',
    2, 16,
    advice: 'Wash bedding and clothes in hot water and dry in sun.',
  ),
  _Condition(
    'Tinea corporis (ringworm)',
    '1) Clotrimazole 1% cream - apply twice daily x 3 weeks\n'
        '2) Keep skin dry, avoid sharing towels',
    5, 16,
    advice: 'Continue cream 1 week after the rash disappears.',
  ),
  _Condition(
    'Enteric fever (typhoid), clinically suspected',
    '1) Tablet Cefixime 100 mg twice daily x 10 days\n'
        '2) Syrup Paracetamol SOS for fever\n'
        '3) ORS and soft home-cooked diet',
    5, 16,
    fever: true,
    advice: 'Advised Widal/blood culture. Drink only boiled water.',
  ),
  _Condition(
    'Suspected dengue fever',
    '1) Paracetamol only for fever (no ibuprofen/aspirin)\n'
        '2) ORS and plenty of fluids\n'
        '3) CBC with platelet count daily for 3 days',
    3, 16,
    fever: true,
    advice: 'Report immediately for bleeding, severe abdominal pain or persistent vomiting.',
  ),
  _Condition(
    'Acute otitis media (ear infection)',
    '1) Syrup Amoxicillin 250 mg/5 ml - 5 ml three times/day x 5 days\n'
        '2) Syrup Paracetamol 5 ml SOS for pain/fever\n'
        '3) Keep ear dry; nothing to be put in the ear',
    1, 10,
    fever: true,
    advice: 'Review after 3 days if discharge or pain continues.',
  ),
  _Condition(
    'Bacterial conjunctivitis',
    '1) Moxifloxacin 0.5% eye drops - 1 drop 4 times/day x 5 days\n'
        '2) Clean eyes with boiled cooled water',
    2, 16,
    advice: 'Separate towel and pillow. Child may return to play after 24-48 hours.',
  ),
  _Condition(
    'Impetigo / skin boils (bacterial skin infection)',
    '1) Mupirocin 2% ointment - apply 3 times/day x 7 days\n'
        '2) Syrup Cephalexin 125 mg/5 ml - 5 ml three times/day x 5 days\n'
        '3) Wash with antiseptic solution, keep nails short',
    2, 12,
    advice: 'Do not scratch. Review in 1 week.',
  ),
  _Condition(
    'Vitamin D deficiency with early rickets',
    '1) Cholecalciferol 60,000 IU sachet once weekly x 6 weeks\n'
        '2) Calcium syrup 5 ml once daily x 2 months\n'
        '3) Morning sunlight 20-30 minutes daily',
    1, 10,
    advice: 'Review in 2 months with repeat Vitamin D level if possible.',
  ),
  _Condition(
    'Dental caries (multiple)',
    '1) Syrup Paracetamol SOS for toothache\n'
        '2) Fluoride toothpaste, brush twice daily\n'
        '3) Referred to dental clinic for filling',
    6, 16,
    advice: 'Avoid sweets and sticky snacks. Rinse mouth after meals.',
  ),
  _Condition(
    'Allergic rhinitis',
    '1) Tablet Cetirizine 5 mg at bedtime x 7 days\n'
        '2) Saline nasal wash twice daily\n'
        '3) Avoid dust and smoke exposure',
    5, 16,
    advice: 'Cover mouth/nose during sweeping. Review if symptoms persist.',
  ),
  _Condition(
    'Urinary tract infection',
    '1) Tablet Cefixime 100 mg twice daily x 7 days\n'
        '2) Increase water intake\n'
        '3) Urine routine and culture advised',
    3, 14,
    fever: true,
    advice: 'Maintain genital hygiene. Review with urine report.',
  ),
  _Condition(
    'Chickenpox (varicella)',
    '1) Calamine lotion on lesions 3 times/day\n'
        '2) Syrup Paracetamol SOS for fever\n'
        '3) Trim nails; keep child isolated until lesions crust',
    2, 12,
    fever: true,
    advice: 'No school for 7 days. Avoid contact with infants and pregnant women.',
  ),
  _Condition(
    'Head lice (pediculosis capitis)',
    '1) Permethrin 1% lotion on scalp, leave 10 minutes, wash off; '
        'repeat after 7 days\n'
        '2) Fine-tooth comb daily',
    5, 12,
    advice: 'Check all family members. Do not share combs or caps.',
  ),
  _Condition(
    'Acute viral hepatitis A (jaundice)',
    '1) Oral fluids, ORS, easily digested home food\n'
        '2) Avoid fatty/oily food\n'
        '3) Syrup Paracetamol only if fever (avoid other medicines)',
    4, 14,
    advice: 'Liver function test advised. Strict hand hygiene; rest at home.',
  ),
  _Condition(
    'Bronchiolitis',
    '1) Saline nasal drops before feeds\n'
        '2) Syrup Paracetamol 2.5 ml SOS for fever\n'
        '3) Small frequent feeds, keep head raised',
    1, 2,
    fever: true,
    advice: 'Refer to hospital if fast breathing, chest indrawing or poor feeding.',
  ),
  _Condition(
    'Minor burn (superficial, first degree)',
    '1) Silver sulfadiazine 1% cream twice daily after cleaning\n'
        '2) Syrup Paracetamol SOS for pain\n'
        '3) Keep area clean and covered',
    3, 12,
    advice: 'Do not apply toothpaste/ghee. Review in 3 days.',
  ),
  _Condition(
    'Routine health check-up - growth monitoring and immunization review',
    '1) Vitamin A supplementation as per schedule\n'
        '2) Deworming tablet Albendazole 400 mg (age above 2 years)\n'
        '3) Vaccines due as per national immunization schedule advised',
    1, 8,
    advice: 'Immunization card to be created at the nearest health centre.',
  ),
];

const _hindiMale = [
  'Aarav', 'Rohan', 'Arjun', 'Aditya', 'Karan', 'Rahul', 'Suraj', 'Deepak',
  'Ravi', 'Manish', 'Vivek', 'Nikhil', 'Aman', 'Yash', 'Harsh', 'Pranav',
  'Ritesh', 'Sunil', 'Gaurav', 'Amit', 'Pawan', 'Sachin', 'Ankit', 'Mohit',
  'Vikas', 'Raju', 'Golu', 'Lucky',
];
const _hindiFemale = [
  'Ananya', 'Diya', 'Priya', 'Kavya', 'Meera', 'Pooja', 'Riya', 'Neha',
  'Sneha', 'Lakshmi', 'Anjali', 'Sunita', 'Radha', 'Khushi', 'Muskan',
  'Nandini', 'Shreya', 'Tanvi', 'Savita', 'Komal', 'Jyoti', 'Aarti',
  'Gudiya', 'Pinky', 'Kajal', 'Sapna',
];
const _muslimMale = [
  'Mohammed Ayaan', 'Imran', 'Sahil', 'Faizan', 'Zaid', 'Irfan', 'Arman',
  'Rehan', 'Danish', 'Salman', 'Shahid', 'Adnan',
];
const _muslimFemale = [
  'Sana', 'Fatima', 'Aisha', 'Zoya', 'Rubina', 'Nazia', 'Shabnam', 'Alisha',
  'Iqra', 'Mehek', 'Afreen', 'Ayesha',
];
const _hindiSurnames = [
  'Kumar', 'Yadav', 'Singh', 'Verma', 'Sharma', 'Gupta', 'Chauhan', 'Valmiki',
  'Rathod', 'Pawar', 'Jadhav', 'Shinde', 'Reddy', 'Naidu', 'Das', 'Mondal',
  'Sahu', 'Prasad', 'Jatav', 'Paswan', 'Mishra', 'Thakur',
];
const _muslimSurnames = ['Khan', 'Ansari', 'Sheikh', 'Qureshi', 'Siddiqui', 'Malik'];
const _fatherNames = [
  'Ramesh', 'Suresh', 'Mahesh', 'Mohan', 'Lakshman', 'Raju', 'Dilip', 'Mangal',
  'Bhola', 'Ganesh', 'Prakash', 'Sanjay', 'Vijay', 'Rajesh', 'Kishan',
];
const _motherNames = [
  'Sita', 'Geeta', 'Savitri', 'Babita', 'Sunita', 'Kamla', 'Meena', 'Rekha',
  'Shanti', 'Laxmi', 'Pushpa', 'Durga', 'Sharda', 'Kavita',
];
const _muslimFathers = ['Salim', 'Rafiq', 'Aslam', 'Iqbal', 'Naseem', 'Shakeel', 'Javed'];
const _muslimMothers = ['Hasina', 'Rukhsana', 'Shabana', 'Parveen', 'Nasreen', 'Farida'];

const _doctors = [
  'dr.vishalverma1@gmail.com',
  'dr.ajaybansal@gmail.com',
];

const _areas = [
  'Dharavi, Mumbai',
  'Govandi, Mumbai',
  'Mankhurd, Mumbai',
  'Sanjay Camp, New Delhi',
  'Jahangirpuri JJ Colony, New Delhi',
  'Nizamuddin Basti, New Delhi',
  'Seelampur, New Delhi',
  'Tiljala, Kolkata',
  'Nochikuppam, Chennai',
  'Yakutpura, Hyderabad',
  'Ejipura, Bengaluru',
  'Bhalswa Dairy, New Delhi',
  'Gandhi Nagar Basti, Roorkee',
  'Pul Mithai, Lucknow',
];

const _pastHistory = [
  'Born at home with local birth attendant; immunization incomplete.',
  'Recurrent cough and cold since infancy.',
  'Hospitalized once for pneumonia at 2 years of age.',
  'Fully immunized as per UIP schedule; no major past illness.',
  'Low birth weight (2.1 kg); exclusive breastfeeding for 4 months only.',
  'Frequent loose motions during monsoon season.',
  'No significant past illness.',
  'Family of 6 living in a one-room house; open drain near home.',
  'Had measles at 3 years of age; recovered well.',
  'History of febrile seizure once at 2 years; no recurrence.',
  'Recurrent skin infections; school attendance irregular.',
  'Father is a daily-wage labourer; mother works as domestic help.',
  'Parents are rag-pickers; child often unsupervised during day.',
  'Mild malnutrition noted at last camp; on supplementary food.',
];

const _allergies = [
  'None known', 'None known', 'None known', 'None known', 'None known',
  'None known', 'None known', 'Dust and smoke (wheezing)',
  'Peanuts (rash)', 'Dust allergy', 'Cold air (sneezing)',
];

T _pick<T>(Random r, List<T> list) => list[r.nextInt(list.length)];

class SeedData {
  static final _db = FirebaseFirestore.instance;

  /// Adds [count] dummy patients with 1-3 visits each. Returns count added.
  static Future<int> addDummyPatients({int count = 50}) async {
    final rnd = Random();
    final patients = _db.collection('patients');
    final batch = _db.batch();
    final usedNames = <String>{};
    final now = DateTime.now();

    for (var i = 0; i < count; i++) {
      final isMuslim = rnd.nextInt(100) < 18;
      final isMale = rnd.nextBool();

      // first name only (unique where possible)
      var fullName = '';
      var tries = 0;
      do {
        if (isMuslim) {
          fullName = _pick(rnd, isMale ? _muslimMale : _muslimFemale);
        } else {
          fullName = _pick(rnd, isMale ? _hindiMale : _hindiFemale);
        }
        tries++;
      } while (!usedNames.add(fullName) && tries < 50);

      final isFather = rnd.nextInt(100) < 55;
      final guardianFirst = isMuslim
          ? _pick(rnd, isFather ? _muslimFathers : _muslimMothers)
          : _pick(rnd, isFather ? _fatherNames : _motherNames);
      final guardian = '$guardianFirst (${isFather ? 'Father' : 'Mother'})';

      final age = 1 + rnd.nextInt(16); // 1 to 16
      final doc = patients.doc();
      final code = doc.id.substring(0, 6).toUpperCase();

      // history: 1-2 lines
      final history = <String>{_pick(rnd, _pastHistory), _pick(rnd, _pastHistory)}.join(' ');

      batch.set(doc, {
        'code': code,
        'name': fullName,
        'guardian': guardian,
        'age': age,
        'gender': isMale ? 'Male' : 'Female',
        'area': _pick(rnd, _areas),
        'phone': '9000${100000 + rnd.nextInt(900000)}', // dummy number
        'allergies': _pick(rnd, _allergies),
        'notes': history,
        'fingerprintId': '',
        'createdAt': Timestamp.fromDate(now.subtract(Duration(days: 400 + rnd.nextInt(200)))),
        'isDummy': true,
      });

      // 1 to 3 visits, newest first in offsets
      final visitCount = 1 + rnd.nextInt(3);
      var daysAgo = rnd.nextInt(25); // latest visit
      final eligible = _conditions
          .where((c) => age >= c.minAge && age <= c.maxAge)
          .toList();

      for (var v = 0; v < visitCount; v++) {
        final c = _pick(rnd, eligible);
        final baseWt = age < 2 ? 8.5 + rnd.nextDouble() * 2 : (age * 2 + 8);
        final wt = (baseWt * (0.78 + rnd.nextDouble() * 0.3)).toStringAsFixed(1);
        final vitals = StringBuffer('Wt: $wt kg.');
        if (c.fever) {
          vitals.write(' Temp: ${(99.4 + rnd.nextDouble() * 3.6).toStringAsFixed(1)} F.');
        }
        final notes = '$vitals ${c.advice}'.trim();

        final hour = 9 + rnd.nextInt(7);
        final minute = rnd.nextInt(60);
        final date = DateTime(now.year, now.month, now.day, hour, minute)
            .subtract(Duration(days: daysAgo));

        batch.set(doc.collection('visits').doc(), {
          'date': Timestamp.fromDate(date),
          'diagnosis': c.diagnosis,
          'medications': c.medications,
          'notes': notes,
          'doctor': _pick(rnd, _doctors),
          'reports': <Map<String, String>>[],
        });

        daysAgo += 30 + rnd.nextInt(150); // earlier visits are older
      }
    }

    await batch.commit();
    return count;
  }

  /// Removes every record that was added by addDummyPatients().
  static Future<int> deleteDummyPatients() async {
    final snap =
        await _db.collection('patients').where('isDummy', isEqualTo: true).get();
    for (final d in snap.docs) {
      final visits = await d.reference.collection('visits').get();
      for (final v in visits.docs) {
        await v.reference.delete();
      }
      await d.reference.delete();
    }
    return snap.size;
  }
}
