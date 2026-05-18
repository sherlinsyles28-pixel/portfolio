import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

// ------------------ Global Lists ------------------
List<String> favoriteProducts = [];
List<String> orderHistory = [];

// ------------------ MyApp ------------------
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();

  static _MyAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<_MyAppState>();
}

class _MyAppState extends State<MyApp> {
  bool darkMode = false;

  void toggleDarkMode(bool value) {
    setState(() {
      darkMode = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Hyper App',
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
      home: const StartPage(),
    );
  }
}

// ------------------ Start Page ------------------
class StartPage extends StatelessWidget {
  const StartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
          ),
          child: const Text(
            "Get In",
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const MainPage()),
            );
          },
        ),
      ),
    );
  }
}
// ------------------- Search Page -------------------
class SearchPage extends StatelessWidget {
  final bool searching;
  final TextEditingController controller;
  final VoidCallback onCancel;
  final List<Map<String, dynamic>> searchResults;
  final Function(String) onSearch;

  const SearchPage(
      {super.key,
      required this.searching,
      required this.controller,
      required this.onCancel,
      required this.searchResults,
      required this.onSearch});

  @override
  Widget build(BuildContext context) {
    if (!searching) {
      return const Center(
          child: Text("Tap search icon to start searching 🔍"));
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  onChanged: onSearch,
                  decoration: InputDecoration(
                    hintText: "Search here...",
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        controller.clear();
                        onSearch('');
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              TextButton(onPressed: onCancel, child: const Text("Cancel"))
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: searchResults.isEmpty
                ? const Center(child: Text("No results found"))
                : GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 15,
                            crossAxisSpacing: 15),
                    itemCount: searchResults.length,
                    itemBuilder: (context, index) {
                      var product = searchResults[index];
                      bool liked =
                          favoriteProducts.contains(product["name"]);
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.shopping_bag, size: 40),
                              const SizedBox(height: 10),
                              Text(product["name"]),
                              if (product["price"] != null)
                                Text("₹${product["price"].toString()}"),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.star,
                                      color: Colors.orange, size: 16),
                                  Text(product["rating"].toString())
                                ],
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  IconButton(
                                    icon: Icon(
                                      liked
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: Colors.red,
                                    ),
                                    onPressed: () {
                                      if (liked) {
                                        favoriteProducts
                                            .remove(product["name"]);
                                      } else {
                                        favoriteProducts
                                            .add(product["name"]);
                                      }
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.add_shopping_cart),
                                    onPressed: () {
                                      orderHistory.add(product["name"]);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                              content: Text(
                                                  "${product["name"]} added to cart")));
                                    },
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                      );
                    }),
          )
        ],
      ),
    );
  }
}

// ------------------ Main Page ------------------
class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int selectedIndex = 0;
  bool searching = false;
  String language = "English";
  String name = "User Name";
  String email = "user@email.com";
  TextEditingController searchController = TextEditingController();
  List<Map<String, dynamic>> searchResults = [];

  void onItemTapped(int index) {
    setState(() {
      selectedIndex = index;
      searching = index == 1;
    });
  }

  void performSearch(String query) {
    searchResults.clear();
    if (query.isEmpty) return;
    Map<String, List<Map<String, dynamic>>> allProducts = ShopPage.allProducts;
    allProducts.forEach((category, products) {
      for (var product in products) {
        if (product["name"]
            .toString()
            .toLowerCase()
            .contains(query.toLowerCase())) {
          searchResults.add({
            "name": product["name"],
            "price": product["price"],
            "rating": product["rating"],
            "category": category,
            "subItems": product["subItems"] ?? []
          });
        }
      }
    });
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    List pages = [
      const HomePage(),
      SearchPage(
        searching: searching,
        controller: searchController,
        onCancel: () {
          setState(() {
            searching = false;
            selectedIndex = 0;
            searchController.clear();
            searchResults.clear();
          });
        },
        searchResults: searchResults,
        onSearch: performSearch,
      ),
      ProfilePage(
        name: name,
        email: email,
        language: language,
        onEdit: () async {
          var result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  EditProfilePage(name: name, email: email),
            ),
          );
          if (result != null) {
            setState(() {
              name = result["name"];
              email = result["email"];
            });
          }
        },
        onLanguage: () async {
          var result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => LanguagePage(language: language),
            ),
          );
          if (result != null) {
            setState(() {
              language = result;
            });
          }
        },
        onOrderHistory: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const OrderHistoryPage(),
              ));
        },
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Hyper App"),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              setState(() {
                selectedIndex = 1;
                searching = true;
              });
            },
          )
        ],
      ),
      body: pages[selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: "Search"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}

// ------------------ Home Page ------------------
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Widget quickCard(BuildContext context, IconData icon, String title) {
    return GestureDetector(
      onTap: () {
        if (title == "Shop") {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => const ShopPage()));
        }
        if (title == "Favorites") {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => const FavoritesPage()));
        }
        if (title == "Settings") {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => const SettingsPage()));
        }
        if (title == "Order History") {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => const OrderHistoryPage()));
        }
        
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: Colors.blue),
            const SizedBox(height: 10),
            Text(title)
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          "Welcome to Hyper 🚀",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 30),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          children: [
            quickCard(context, Icons.shopping_cart, "Shop"),
            quickCard(context, Icons.favorite, "Favorites"),
            quickCard(context, Icons.settings, "Settings"),
            quickCard(context, Icons.history, "Order History"),
          ],
        )
      ],
    );
  }
}

// ------------------ Shop Page ------------------
class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  static Map<String, List<Map<String, dynamic>>> allProducts = {
    "Electronics": [
      {
        "name": "Phones",
        "price": 0,
        "rating": 4.6,
        "subItems": [
          {"name": "Apple iPhone 17 Pro Max", "price": 149900},
          {"name": "Apple iPhone 17 Pro", "price": 134900},
          {"name": "Apple iPhone 17", "price": 82900},
          {"name": "Apple iPhone 16", "price": 64900},
          {"name": "Apple iPhone 13", "price": 28699},
          {"name": "Samsung Samsung Galaxy Z Fold7 5G", "price": 174999},
          {"name": "Samsung Samsung Galaxy Z Fold6 5G", "price": 105400},
          {"name": "Samsung Samsung Galaxy Z Flip7 5G", "price": 121999},
          {"name": "Samsung Samsung Galaxy Z Flip7 FE 5G", "price": 95999},
          {"name": "Samsung Samsung Galaxy Z Flip7 S26 5G", "price": 87999},
          {"name": "Samsung Samsung Galaxy Z Flip7 S26 plus 5G", "price": 119999},
          {"name": "Samsung Samsung Galaxy Z Flip7 S25 FE 5G", "price": 71999},
          {"name": "Samsung Samsung Galaxy Z Flip7 S25 5G", "price": 80999},
          {"name": "Samsung Samsung Galaxy Z Flip7 S24 5G", "price": 46999},
          {"name": "Samsung Samsung Galaxy Z Flip7 S22 5G", "price": 46190},
          {"name": "Google Pixel 10 Pro Fold 5G", "price": 172999},
          {"name": "Google Pixel 10 Pro XL", "price": 124999},
          {"name": "Google Pixel 9 Pro XL", "price": 70299},
          {"name": "OnePlus 15 5G", "price": 72999},
          {"name": "OnePlus 15R 5G", "price": 47792},
          {"name": "OnePlus 13 5G", "price": 60999},
          {"name": "Redmi Note 15 5G", "price": 24999},
          {"name": "Redmi Note 15 Pro 5G", "price": 31999},
          {"name": "Redmi Note 14 Pro 5G ", "price": 21999},
          {"name": "Redmi Note 12 5G", "price": 10999},
          {"name": "Oppo Find X9 Pro 5G", "price": 109999},
          {"name": "Oppo Reno15 Pro 5G ", "price": 72999},
          {"name": "Motorola Edge 50 Fusion", "price": 18999}
        ]
      },
      {"name": "Laptop", "price": 75000, "rating": 4.7},
      {"name": "Headphones", "price": 1800, "rating": 4.2},
      {"name": "Smartwatch", "price": 1400, "rating": 4.5},
      {"name": "Camera", "price": 6000, "rating": 4.6},
    ],
    "Furniture": [
      {"name": "Chair", "price": 450, "rating": 4.3},
      {"name": "Table", "price": 0, "rating": 4.5},
      {"name": "Desk", "price": 3000, "rating": 4.4},
      {"name": "Bench", "price": 900, "rating": 4.2},
      {"name": "Sofa", "price": 7000, "rating": 4.7},
      {"name": "Cabinet", "price": 2500, "rating": 4.5},
    ],
    "Dress": [
      {"name": "Dress", "price": 700, "rating": 4.5},
      {"name": "T-shirt", "price": 250, "rating": 4.3},
      {"name": "Jeans", "price": 500, "rating": 4.4},
      {"name": "Jacket", "price": 1200, "rating": 4.6},
      {"name": "Hat", "price": 200, "rating": 4.2},
      {"name": "Shoes", "price": 6000, "rating": 4.5},
    ],
    "Toys": [
      {"name": "Teddy Bear", "price": 750, "rating": 4.7},
      {"name": "Puzzle", "price": 375, "rating": 4.4},
      {"name": "RC Car", "price": 600, "rating": 4.6},
      {"name": "Building Blocks", "price": 300, "rating": 4.5},
      {"name": "Doll", "price": 350, "rating": 4.3},
    ],
    "Stationery": [
      {"name": "Notebook", "price": 50, "rating": 4.1},
      {"name": "Pen Set", "price": 100, "rating": 4.3},
      {"name": "Planner", "price": 150, "rating": 4.5},
      {"name": "Markers", "price": 80, "rating": 4.2},
      {"name": "Sticky Notes", "price": 60, "rating": 4.0},
    ],
    "Cosmetics": [
      {"name": "Lipstick", "price": 2000, "rating": 4.6},
      {"name": "Perfume", "price": 5000, "rating": 4.8},
      {"name": "Face Cream", "price": 3000, "rating": 4.5},
      {"name": "Foundation", "price": 2500, "rating": 4.4},
      {"name": "Nail Polish", "price": 800, "rating": 4.3},
    ],
    "Home Goods": [
      {"name": "Lamp", "price": 350, "rating": 4.4},
      {"name": "Rug", "price": 900, "rating": 4.2},
      {"name": "Curtains", "price": 450, "rating": 4.0},
      {"name": "Pillow", "price": 250, "rating": 4.3},
      {"name": "Blanket", "price": 500, "rating": 4.5},
    ],
  };

  @override
  State<ShopPage> createState() => _ShopPageState();
}

// ------------------ Shop Page State ------------------
class _ShopPageState extends State<ShopPage> {
  List cart = [];

  String formatPrice(dynamic price) {
    if (price == null || price == 0) return '';
    String str = price.toString();
    String result = '';
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      result = str[i] + result;
      count++;
      if (count == 3 && i != 0) {
        result = ',' + result;
        count = 0;
      }
    }
    return '₹$result';
  }

  @override
  Widget build(BuildContext context) {
    List<String> categories = ShopPage.allProducts.keys.toList();

    return DefaultTabController(
      length: categories.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Shop"),
          actions: [
            IconButton(
              icon: const Icon(Icons.shopping_cart),
              onPressed: () {
                if (cart.isNotEmpty) {
                  orderHistory.addAll(cart.cast<String>());
                  cart.clear();
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Order Placed!")));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Cart is empty")));
                }
              },
            )
          ],
          bottom: TabBar(
            isScrollable: true,
            tabs: categories.map((c) => Tab(text: c)).toList(),
          ),
        ),
        body: TabBarView(
          children: categories.map((category) {
            List products = ShopPage.allProducts[category]!;
            return GridView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: products.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, mainAxisSpacing: 15, crossAxisSpacing: 15),
              itemBuilder: (context, index) {
                var product = products[index];
                bool liked = favoriteProducts.contains(product["name"]);

                return GestureDetector(
                  onTap: () {
                    if (product.containsKey("subItems")) {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => SubCategoryPage(
                                  title: product["name"],
                                  items: product["subItems"],
                                  formatPrice: formatPrice)));
                    }
                  },
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.shopping_bag, size: 40),
                          const SizedBox(height: 10),
                          Text(product["name"]),
                          Text(formatPrice(product["price"])),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.star,
                                  color: Colors.orange, size: 16),
                              Text(product["rating"].toString())
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                icon: Icon(
                                  liked
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: Colors.red,
                                ),
                                onPressed: () {
                                  setState(() {
                                    liked
                                        ? favoriteProducts
                                            .remove(product["name"])
                                        : favoriteProducts
                                            .add(product["name"]);
                                  });
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_shopping_cart),
                                onPressed: () {
                                  cart.add(product["name"]);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                          content: Text(
                                              "${product["name"]} added to cart")));
                                },
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}

// ------------------ SubCategory Page ------------------
class SubCategoryPage extends StatelessWidget {
  final String title;
  final List items;
  final Function(dynamic) formatPrice;

  const SubCategoryPage(
      {super.key, required this.title, required this.items, required this.formatPrice});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: GridView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, mainAxisSpacing: 15, crossAxisSpacing: 15),
        itemBuilder: (context, index) {
          dynamic item = items[index];
          String name;
          dynamic price;
          if (item is Map<String, dynamic>) {
            name = item["name"];
            price = item["price"];
          } else {
            name = item.toString();
            price = null;
          }
          bool liked = favoriteProducts.contains(name);
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.phone_iphone, size: 40),
                  const SizedBox(height: 10),
                  Text(name),
                  if (price != null) Text(formatPrice(price)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: Icon(
                          liked ? Icons.favorite : Icons.favorite_border,
                          color: Colors.red,
                        ),
                        onPressed: () {
                          if (liked) {
                            favoriteProducts.remove(name);
                          } else {
                            favoriteProducts.add(name);
                          }
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_shopping_cart),
                        onPressed: () {
                          orderHistory.add(name);
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("$name added to cart")));
                        },
                      ),
                    ],
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ------------------ Favorites Page ------------------
class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Favorites ❤️")),
      body: favoriteProducts.isEmpty
          ? const Center(child: Text("No favorites yet"))
          : ListView.builder(
              itemCount: favoriteProducts.length,
              itemBuilder: (context, index) {
                return ListTile(
                  leading: const Icon(Icons.favorite, color: Colors.red),
                  title: Text(favoriteProducts[index]),
                );
              },
            ),
    );
  }
}

// ------------------ Order History Page ------------------
class OrderHistoryPage extends StatelessWidget {
  const OrderHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Order History")),
      body: orderHistory.isEmpty
          ? const Center(child: Text("No orders yet"))
          : ListView.builder(
              itemCount: orderHistory.length,
              itemBuilder: (context, index) {
                return ListTile(
                  leading: const Icon(Icons.shopping_bag),
                  title: Text(orderHistory[index]),
                );
              },
            ),
    );
  }
}

// ------------------ Settings Page ------------------
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool notifications = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text("Dark Mode"),
            value: MyApp.of(context)?.darkMode ?? false,
            onChanged: (value) {
              MyApp.of(context)?.toggleDarkMode(value);
              setState(() {});
            },
          ),
          SwitchListTile(
            title: const Text("Notifications"),
            value: notifications,
            onChanged: (value) {
              setState(() {
                notifications = value;
              });
            },
          ),
          ListTile(
            leading: const Icon(Icons.lock),
            title: const Text("Privacy Settings"),
            onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PrivacyPage(),
                  ));
            },
          ),
          const ListTile(
            leading: Icon(Icons.info),
            title: Text("About App"),
          ),
        ],
      ),
    );
  }
}

// ------------------ Privacy Page ------------------
class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  void openLock(BuildContext context, String title) {
    Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PasswordPage(title: title),
        ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Privacy Settings")),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.lock),
            title: const Text("App Lock"),
            onTap: () => openLock(context, "App Lock"),
          ),
          ListTile(
            leading: const Icon(Icons.visibility_off),
            title: const Text("Hide Apps"),
            onTap: () => openLock(context, "Hide Apps"),
          ),
          ListTile(
            leading: const Icon(Icons.security),
            title: const Text("Private Safe"),
            onTap: () => openLock(context, "Private Safe"),
          ),
        ],
      ),
    );
  }
}

// ------------------ Password Page ------------------
class PasswordPage extends StatefulWidget {
  final String title;
  const PasswordPage({super.key, required this.title});

  @override
  State<PasswordPage> createState() => _PasswordPageState();
}

class _PasswordPageState extends State<PasswordPage> {
  TextEditingController pass = TextEditingController();
  final String correctPassword = "1234";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          children: [
            const Text("Enter Password", style: TextStyle(fontSize: 20)),
            const SizedBox(height: 20),
            TextField(
              controller: pass,
              keyboardType: TextInputType.number,
              obscureText: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                if (pass.text == correctPassword) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Access Granted")));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Wrong Password")));
                }
              },
              child: const Text("Unlock"),
            )
          ],
        ),
      ),
    );
  }
}

// ------------------ Profile Page ------------------
class ProfilePage extends StatelessWidget {
  final String name;
  final String email;
  final String language;
  final VoidCallback onEdit;
  final VoidCallback onLanguage;
  final VoidCallback onOrderHistory;

  const ProfilePage(
      {super.key,
      required this.name,
      required this.email,
      required this.language,
      required this.onEdit,
      required this.onLanguage,
      required this.onOrderHistory});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const CircleAvatar(radius: 55, child: Icon(Icons.person, size: 60)),
        const SizedBox(height: 20),
        Center(
            child: Text(name,
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold))),
        Center(child: Text(email)),
        const SizedBox(height: 20),
        ListTile(
          leading: const Icon(Icons.edit),
          title: const Text("Edit Profile"),
          onTap: onEdit,
        ),
        ListTile(
          leading: const Icon(Icons.language),
          title: const Text("Language Settings"),
          subtitle: Text(language),
          onTap: onLanguage,
        ),
        ListTile(
          leading: const Icon(Icons.history),
          title: const Text("Order History"),
          onTap: onOrderHistory,
        ),
      ],
    );
  }
}

// ------------------ Edit Profile Page ------------------
class EditProfilePage extends StatefulWidget {
  final String name;
  final String email;

  const EditProfilePage({super.key, required this.name, required this.email});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late TextEditingController nameController;
  late TextEditingController emailController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.name);
    emailController = TextEditingController(text: widget.email);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Profile")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: "Name")),
            TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: "Email")),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue, foregroundColor: Colors.white),
              onPressed: () {
                Navigator.pop(context, {
                  "name": nameController.text,
                  "email": emailController.text,
                });
              },
              child: const Text("Save Changes"),
            )
          ],
        ),
      ),
    );
  }
}

// ------------------ Language Page ------------------
class LanguagePage extends StatefulWidget {
  final String language;

  const LanguagePage({super.key, required this.language});

  @override
  State<LanguagePage> createState() => _LanguagePageState();
}

class _LanguagePageState extends State<LanguagePage> {
  String? selectedLanguage;

  @override
  void initState() {
    super.initState();
    selectedLanguage = widget.language;
  }

  Widget languageTile(String lang) {
    return RadioListTile(
      title: Text(lang),
      value: lang,
      groupValue: selectedLanguage,
      onChanged: (value) {
        setState(() {
          selectedLanguage = value as String?;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    List<String> languages = ["English", "Tamil", "Malayalam", "Hindi", "Spanish", "German"];
    return Scaffold(
      appBar: AppBar(title: const Text("Select Language")),
      body: ListView(
        children: [
          ...languages.map((lang) => languageTile(lang)).toList(),
          Padding(
            padding: const EdgeInsets.all(20),
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context, selectedLanguage);
              },
              child: const Text("Save Language"),
            ),
          )
        ],
      ),
    );
  }
}