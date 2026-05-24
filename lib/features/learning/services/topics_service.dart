import 'dart:math';

import '../../../core/util/app_logger.dart';

class TopicsService {
  // List of educational/tech topics for fallback and rotation
  static const List<String> _allTopics = [
    'Flutter Development',
    'Python Programming',
    'JavaScript',
    'React Development',
    'Machine Learning',
    'Data Science',
    'Web Development',
    'Mobile Development',
    'UI/UX Design',
    'Graphic Design',
    'Creative Writing',
    'Photography',
    'Digital Art',
    'Animation',
    'Blockchain',
    'Cybersecurity',
    'Cloud Computing',
    'DevOps',
    'Artificial Intelligence',
    'Game Development',
    'App Development',
    'Database Design',
    'Network Security',
    'Software Engineering',
    'Public Speaking',
    'Content Creation',
    'Social Media Marketing',
    'E-commerce',
    'Product Management',
    'Kotlin Development',
    'Swift Development',
    'Angular Development',
    'Vue.js Development',
    'Node.js Development',
    'TensorFlow',
    'PyTorch',
    'Data Analysis',
    'Business Intelligence',
    'Agile Methodology',
    'Scrum Master',
    'Technical Writing',
    'Video Editing',
    '3D Modeling',
    'Animation Design',
    'Mobile Game Design',
    'AR/VR Development',
    'IoT Development',
    'Robotics',
    'Ethical Hacking',
    'Penetration Testing',
    'Network Administration',
    'System Architecture',
    'Microservices',
    'API Development',
    'GraphQL',
    'REST APIs',
    'MongoDB',
    'PostgreSQL',
    'MySQL',
    'Redis',
    'Docker',
    'Kubernetes',
    'AWS Cloud',
    'Google Cloud',
    'Azure Cloud',
    'Firebase',
    'Supabase',
    'FlutterFlow',
    'No-Code Development',
    'Low-Code Development',
    'WordPress Development',
    'Shopify Development',
    'Magento Development',
    'Salesforce Development',
    'Tableau',
    'Power BI',
    'Excel Advanced',
    'Financial Modeling',
    'Investment Banking',
    'Cryptocurrency',
    'NFT Development',
    'Smart Contracts',
    'Solidity Development',
    'Rust Programming',
    'Go Programming',
    'TypeScript',
    'Dart Programming',
    'SwiftUI',
    'Jetpack Compose',
    'React Native',
    'Xamarin',
    'Ionic Framework',
    'Progressive Web Apps',
    'Serverless Computing',
    'Edge Computing',
    '5G Technology',
    'Quantum Computing',
    'Bioinformatics',
    'Computational Biology',
    'Climate Tech',
    'Renewable Energy',
    'Sustainable Development',
    'Green Technology',
    'Clean Tech',
    'EdTech Development',
    'HealthTech Development',
    'FinTech Development',
    'LegalTech Development',
    'Real Estate Tech',
    'Travel Tech',
    'Food Tech',
    'Sports Tech',
    'Music Technology',
    'Podcast Production',
    'YouTube Content Creation',
    'TikTok Marketing',
    'Instagram Marketing',
    'LinkedIn Marketing',
    'Email Marketing',
    'SEO Optimization',
    'SEM Marketing',
    'Content Strategy',
    'Brand Development',
    'Customer Experience',
    'User Research',
    'Product Design',
    'Service Design',
    'Design Thinking',
    'Innovation Management',
    'Change Management',
    'Leadership Development',
    'Team Management',
    'Conflict Resolution',
    'Negotiation Skills',
    'Time Management',
    'Productivity Hacks',
    'Mindfulness',
    'Stress Management',
    'Work-Life Balance',
    'Personal Finance',
    'Investment Strategies',
    'Retirement Planning',
    'Tax Planning',
    'Estate Planning',
    'Insurance Planning',
    'Debt Management',
    'Credit Building',
    'Budgeting',
    'Saving Strategies',
    'Financial Independence',
    'Early Retirement',
    'Passive Income',
    'Side Hustles',
    'Entrepreneurship',
    'Startup Development',
    'Business Planning',
    'Market Research',
    'Competitive Analysis',
    'Business Strategy',
    'Growth Hacking',
    'Viral Marketing',
    'Influencer Marketing',
    'Affiliate Marketing',
    'Dropshipping',
    'Print on Demand',
    'E-book Publishing',
    'Online Course Creation',
    'Membership Sites',
    'Software as Service',
    'Mobile App Business',
    'Consulting Business',
    'Freelancing',
    'Remote Work',
    'Digital Nomad',
    'Location Independence',
    'Language Learning',
    'Speed Reading',
    'Memory Improvement',
    'Critical Thinking',
    'Problem Solving',
    'Decision Making',
    'Strategic Planning',
    'Risk Management',
    'Quality Assurance',
    'Testing Methodologies',
    'Agile Testing',
    'Automation Testing',
    'Performance Testing',
    'Security Testing',
    'Usability Testing',
    'Accessibility Testing',
    'Cross-Browser Testing',
    'Mobile Testing',
    'API Testing',
    'Database Testing',
    'Integration Testing',
    'System Testing',
    'User Acceptance Testing',
    'Regression Testing',
    'Smoke Testing',
    'Sanity Testing',
    'Exploratory Testing',
    'Ad-hoc Testing',
    'Monkey Testing',
    'Gorilla Testing',
  ];

  /// Fetch trending topics using a simulated approach
  Future<List<String>> fetchTrendingTopics() async {
    try {
      // Simulate API call delay
      await Future.delayed(const Duration(milliseconds: 800));

      // Get random topics to simulate "trending"
      final random = Random();
      final shuffled = List<String>.from(_allTopics)..shuffle(random);

      // Select topics that could be considered "trending"
      final trendingKeywords = [
        'AI',
        'Machine Learning',
        'Blockchain',
        'Cloud',
        'Mobile',
        'Web',
        'Data Science',
        'Cybersecurity',
        'DevOps',
        'Flutter',
        'React',
        'Python',
        'JavaScript',
        'TypeScript',
        'Docker',
        'Kubernetes',
      ];

      final trendingTopics = shuffled
          .where((topic) {
            return trendingKeywords.any(
              (keyword) => topic.toLowerCase().contains(keyword.toLowerCase()),
            );
          })
          .take(12)
          .toList();

      // If we don't have enough trending topics, add some random ones
      if (trendingTopics.length < 8) {
        final additionalTopics = shuffled
            .where((topic) => !trendingTopics.contains(topic))
            .take(12 - trendingTopics.length)
            .toList();
        trendingTopics.addAll(additionalTopics);
      }

      AppLogger.info('Generated ${trendingTopics.length} trending topics');
      return trendingTopics;
    } catch (e) {
      AppLogger.error('Failed to generate trending topics: $e');
      return _getRandomFallbackTopics();
    }
  }

  /// Fetch educational topics with variety
  Future<List<String>> fetchEducationalTopics() async {
    try {
      // Try to get trending topics first
      final trendingTopics = await fetchTrendingTopics();
      if (trendingTopics.isNotEmpty) {
        return trendingTopics;
      }
    } catch (e) {
      AppLogger.error('Trending topics generation failed: $e');
    }

    // Fallback to random topics
    return _getRandomFallbackTopics();
  }

  /// Get random topics from fallback list
  List<String> _getRandomFallbackTopics() {
    final random = Random();
    final shuffled = List<String>.from(_allTopics)..shuffle(random);
    return shuffled.take(12).toList();
  }

  /// Get topics by category
  List<String> getTopicsByCategory(String category) {
    final Map<String, List<String>> categoryTopics = {
      'programming': [
        'Flutter Development',
        'Python Programming',
        'JavaScript',
        'React Development',
        'Machine Learning',
        'Data Science',
        'Web Development',
        'Mobile Development',
      ],
      'design': [
        'UI/UX Design',
        'Graphic Design',
        'Creative Writing',
        'Photography',
        'Digital Art',
        'Animation',
      ],
      'business': [
        'Digital Marketing',
        'Project Management',
        'Business Analytics',
        'Financial Planning',
        'E-commerce',
        'Product Management',
      ],
      'personal': [
        'Public Speaking',
        'Content Creation',
        'Social Media Marketing',
        'Time Management',
        'Leadership Skills',
        'Communication Skills',
      ],
    };

    return categoryTopics[category.toLowerCase()] ?? _getRandomFallbackTopics();
  }

  /// Refresh topics with new data
  Future<List<String>> refreshTopics() async {
    AppLogger.info('Refreshing topics...');
    return await fetchEducationalTopics();
  }
}
