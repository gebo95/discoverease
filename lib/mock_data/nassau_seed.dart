import '../models/admin_place.dart';

/// Starter places for Nassau. They load as DRAFTS: names, areas and general
/// descriptions only. Pins are approximate and there are no photos, hours,
/// phone numbers or prices, so nothing here is guessed as fact. Add a real
/// photo, check the pin and details, then publish each one.
const nassauSeedPlaces = <AdminPlace>[
  AdminPlace(
    id: 'seed-nassau-junkanoo-beach',
    title: 'Junkanoo Beach',
    category: 'Activities',
    subcategories: ['Beach'],
    destinationId: 'nassau',
    destination: 'Nassau',
    areaId: 'downtown-nassau',
    location: 'Downtown Nassau',
    description:
        'A public beach a short distance from the cruise port, popular for swimming, '
        'sunbathing and a casual drink or snack by the water.',
    whyYoullLoveIt: 'Easy to reach from downtown, with beach time and food close by.',
    perfectFor: ['Friends', 'Families', 'Relaxing'],
    latitude: 25.0786,
    longitude: -77.3499,
  ),
  AdminPlace(
    id: 'seed-nassau-queens-staircase',
    title: "Queen's Staircase",
    category: 'Activities',
    subcategories: ['Nature'],
    destinationId: 'nassau',
    destination: 'Nassau',
    areaId: 'downtown-nassau',
    location: 'Downtown Nassau',
    description:
        'A historic limestone staircase carved into the rock, set in a shaded gorge with '
        'tropical plants and a small waterfall at the top.',
    whyYoullLoveIt: 'A quick, free stop with history and good photos.',
    perfectFor: ['Photography', 'Culture Lovers', 'Budget Travelers'],
    latitude: 25.0744,
    longitude: -77.3442,
  ),
  AdminPlace(
    id: 'seed-nassau-fort-fincastle',
    title: 'Fort Fincastle',
    category: 'Tours',
    subcategories: ['Historic Tour'],
    destinationId: 'nassau',
    destination: 'Nassau',
    areaId: 'downtown-nassau',
    location: 'Downtown Nassau',
    description:
        'An 18th-century fort on a hill above downtown, with a water tower lookout that '
        'gives wide views over Nassau and the harbour.',
    whyYoullLoveIt: 'One of the best viewpoints in the city, with history on the way up.',
    perfectFor: ['Culture Lovers', 'Photography', 'Families'],
    latitude: 25.0735,
    longitude: -77.3438,
  ),
  AdminPlace(
    id: 'seed-nassau-pirates-of-nassau',
    title: 'Pirates of Nassau Museum',
    category: 'Tours',
    subcategories: ['Historic Tour'],
    destinationId: 'nassau',
    destination: 'Nassau',
    areaId: 'downtown-nassau',
    location: 'Downtown Nassau',
    description:
        "A museum about Nassau's pirate history, with displays and a walk through a "
        'recreated ship and waterfront.',
    whyYoullLoveIt: 'A fun, hands-on look at the story behind the island.',
    perfectFor: ['Families', 'Culture Lovers', 'Friends'],
    latitude: 25.0775,
    longitude: -77.3425,
  ),
  AdminPlace(
    id: 'seed-nassau-straw-market',
    title: 'Nassau Straw Market',
    category: 'Shopping',
    subcategories: ['Markets', 'Local Crafts', 'Souvenirs'],
    destinationId: 'nassau',
    destination: 'Nassau',
    areaId: 'downtown-nassau',
    location: 'Downtown Nassau',
    description:
        'A busy market on Bay Street with handmade straw goods, crafts, souvenirs and '
        'gifts from many local vendors.',
    whyYoullLoveIt: 'The place to pick up handmade souvenirs and chat with local makers.',
    perfectFor: ['Friends', 'Families', 'Budget Travelers'],
    latitude: 25.0789,
    longitude: -77.3417,
  ),
  AdminPlace(
    id: 'seed-nassau-graycliff',
    title: 'Graycliff',
    category: 'Dining',
    subcategories: ['Fine Dining'],
    destinationId: 'nassau',
    destination: 'Nassau',
    areaId: 'downtown-nassau',
    location: 'Downtown Nassau',
    description:
        'A historic hotel and restaurant in downtown Nassau known for fine dining in a '
        'colonial-era setting.',
    whyYoullLoveIt: 'A special-occasion dinner with a lot of character.',
    perfectFor: ['Couples', 'Special Occasions', 'Date Night'],
    latitude: 25.0775,
    longitude: -77.3463,
  ),
  AdminPlace(
    id: 'seed-nassau-arawak-cay-fish-fry',
    title: 'Arawak Cay Fish Fry',
    category: 'Dining',
    subcategories: ['Caribbean', 'Seafood', 'Casual Dining'],
    destinationId: 'nassau',
    destination: 'Nassau',
    areaId: 'west-nassau',
    location: 'Arawak Cay',
    description:
        'A row of casual local eateries serving Bahamian seafood such as conch, fried '
        'fish and cracked conch, with a lively seaside atmosphere.',
    whyYoullLoveIt: 'Where locals eat: relaxed, tasty and full of Bahamian flavour.',
    perfectFor: ['Foodies', 'Friends', 'Budget Travelers'],
    latitude: 25.0763,
    longitude: -77.3600,
  ),
  AdminPlace(
    id: 'seed-nassau-cable-beach',
    title: 'Cable Beach',
    category: 'Activities',
    subcategories: ['Beach', 'Water Sports'],
    destinationId: 'nassau',
    destination: 'Nassau',
    areaId: 'cable-beach',
    location: 'Cable Beach',
    description:
        'A long stretch of white sand with resorts, restaurants and water sports along '
        'the shore.',
    whyYoullLoveIt: 'A big, easy beach day with plenty to eat and do nearby.',
    perfectFor: ['Couples', 'Families', 'Sunset Lovers'],
    latitude: 25.0833,
    longitude: -77.3967,
  ),
  AdminPlace(
    id: 'seed-nassau-cabbage-beach',
    title: 'Cabbage Beach',
    category: 'Activities',
    subcategories: ['Beach', 'Water Sports'],
    destinationId: 'nassau',
    destination: 'Nassau',
    areaId: 'paradise-island',
    location: 'Paradise Island',
    description:
        "One of Paradise Island's best-known beaches, with soft sand, clear water and "
        'water sports on offer.',
    whyYoullLoveIt: 'A classic Bahamas beach with lots of space to spread out.',
    perfectFor: ['Couples', 'Friends', 'Relaxing'],
    latitude: 25.0885,
    longitude: -77.3194,
  ),
  AdminPlace(
    id: 'seed-nassau-atlantis',
    title: 'Atlantis Paradise Island',
    category: 'Activities',
    subcategories: ['Family Fun'],
    destinationId: 'nassau',
    destination: 'Nassau',
    areaId: 'paradise-island',
    location: 'Paradise Island',
    description:
        'A large resort on Paradise Island with a water park, marine habitats, dining, '
        'shops and entertainment.',
    whyYoullLoveIt: 'A full day of water slides, sea life and dining in one place.',
    perfectFor: ['Families', 'Groups', 'Friends'],
    latitude: 25.0865,
    longitude: -77.3237,
  ),
  AdminPlace(
    id: 'seed-nassau-clifton-heritage',
    title: 'Clifton Heritage National Park',
    category: 'Activities',
    subcategories: ['Nature', 'Snorkeling & Diving'],
    destinationId: 'nassau',
    destination: 'Nassau',
    areaId: 'west-nassau',
    location: 'West Nassau',
    description:
        'A coastal national park on the west of the island with historic ruins, '
        'walking trails, sea cliffs and an underwater sculpture area.',
    whyYoullLoveIt: 'Quiet, scenic and full of history, away from the busy parts of town.',
    perfectFor: ['Culture Lovers', 'Adventure Seekers', 'Photography'],
    latitude: 25.0138,
    longitude: -77.5136,
  ),
];
