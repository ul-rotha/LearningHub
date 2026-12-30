import '../models/customer.dart';

/// Filter option representing every customer tier.
const String kAllCustomerTier = 'All';

/// Editable customer loyalty tiers.
const List<String> kCustomerTiers = ['Regular', 'Silver', 'Gold'];

/// Sample customer records used until connected to a real backend.
const List<Customer> kSampleCustomers = [
  Customer(
    id: 'c1',
    name: 'Sokha Dara',
    phone: '+855 12 345 678',
    email: 'sokha.dara@example.com',
    tier: 'Gold',
    points: 1240,
  ),
  Customer(
    id: 'c2',
    name: 'Rith Chan',
    phone: '+855 15 224 190',
    email: 'rith.chan@example.com',
    tier: 'Silver',
    points: 580,
  ),
  Customer(
    id: 'c3',
    name: 'Mei Lin',
    phone: '+855 10 778 231',
    email: 'mei.lin@example.com',
    tier: 'Regular',
    points: 145,
  ),
  Customer(
    id: 'c4',
    name: 'Vannak Pov',
    phone: '+855 16 901 442',
    email: 'vannak.pov@example.com',
    tier: 'Gold',
    points: 2310,
  ),
  Customer(
    id: 'c5',
    name: 'Arun Srey',
    phone: '+855 12 886 510',
    email: 'arun.srey@example.com',
    tier: 'Regular',
    points: 72,
  ),
  Customer(
    id: 'c6',
    name: 'David Chen',
    phone: '+855 93 412 889',
    email: 'david.chen@example.com',
    tier: 'Silver',
    points: 430,
  ),
  Customer(
    id: 'c7',
    name: 'Nary Khem',
    phone: '+855 17 550 314',
    email: 'nary.khem@example.com',
    tier: 'Regular',
    points: 210,
  ),
  Customer(
    id: 'c8',
    name: 'Pichba Thuon',
    phone: '+855 11 663 027',
    email: 'pichba.thuon@example.com',
    tier: 'Gold',
    points: 1765,
  ),
];
