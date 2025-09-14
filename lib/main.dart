import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(IncGame());

class IncGame extends StatefulWidget {
  const IncGame({super.key});
  @override
  State<IncGame> createState() => _IncGameState();
}

class _IncGameState extends State<IncGame> {
  double coins = 0;
  int tapPower = 1;
  int autoPower = 0;

  int upgrade1Count = 0;
  int upgrade2Count = 0;
  int superUpgrade3Count = 0;

  int upgrade1Cost = 10;
  int upgrade2Cost = 100;
  int superUpgrade3Cost = 500;

  int rebirths = 0;
  int prestiges = 0;

  Timer? timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(Duration(seconds: 1), (x) {
      setState(() {
        coins += autoPower * multiplier();
      });
    });
  }

  double multiplier() {
    return (1 + rebirths * 2.5) * pow(1.5, prestiges);
  }

  int rebirthCost() {
    return 1000 * (1 + 2 * rebirths);
  }

  void tapCoin() {
    setState(() {
      coins += tapPower * multiplier();
    });
  }

  void buyUpgrade1() {
    if (coins >= upgrade1Cost) {
      setState(() {
        coins -= upgrade1Cost;
        tapPower++;
        upgrade1Count++;
        upgrade1Cost = (upgrade1Cost * 1.5).toInt();
      });
    }
  }

  void buyUpgrade2() {
    if (coins >= upgrade2Cost) {
      setState(() {
        coins -= upgrade2Cost;
        autoPower++;
        upgrade2Count++;
        upgrade2Cost *= 2;
      });
    }
  }

  void buySuperUpgrade3() {
    if (coins >= superUpgrade3Cost) {
      setState(() {
        coins -= superUpgrade3Cost;
        autoPower += 5;
        superUpgrade3Count++;
        superUpgrade3Cost *= 2;
      });
    }
  }

  void doRebirth() {
    if (coins >= rebirthCost()) {
      setState(() {
        rebirths++;
        coins = 0;
        tapPower = 1;
        autoPower = 0;
        upgrade1Count = 0;
        upgrade2Count = 0;
        superUpgrade3Count = 0;
        upgrade1Cost = 10;
        upgrade2Cost = 100;
        superUpgrade3Cost = 500;
      });
    }
  }

  void doPrestige() {
    if (rebirths >= 10) {
      setState(() {
        prestiges++;
        rebirths = 0;
        coins = 0;
        tapPower = 1;
        autoPower = 0;
        upgrade1Count = 0;
        upgrade2Count = 0;
        superUpgrade3Count = 0;
        upgrade1Cost = 10;
        upgrade2Cost = 100;
        superUpgrade3Cost = 500;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    double tapGain = tapPower * multiplier();
    double autoPerSec = autoPower * multiplier();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: Scaffold(
        appBar: AppBar(title: Text("Incremental Clicker")),
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.all(10),
            children: [
              Text("Upgrades", style: TextStyle(fontSize: 20, color: Colors.amber)),
              ListTile(
                title: Text("Upgrade 1 (+1 per tap) - $upgrade1Cost"),
                subtitle: Text("Bought: $upgrade1Count"),
                trailing: ElevatedButton(onPressed: buyUpgrade1, child: Text("buy")),
              ),
              if (upgrade1Count >= 7)
                ListTile(
                  title: Text("Upgrade 2 (+1/sec) - $upgrade2Cost"),
                  subtitle: Text("Bought: $upgrade2Count"),
                  trailing: ElevatedButton(onPressed: buyUpgrade2, child: Text("buy")),
                ),
              if (rebirths >= 1)
                ListTile(
                  title: Text("Upgrade 3 (+5/sec) - $superUpgrade3Cost"),
                  subtitle: Text("Bought: $superUpgrade3Count"),
                  trailing: ElevatedButton(onPressed: buySuperUpgrade3, child: Text("buy")),
                ),
              Divider(),
              Text("Rebirth", style: TextStyle(fontSize: 20, color: Colors.greenAccent)),
              ListTile(
                title: Text("Cost: ${rebirthCost()}"),
                subtitle: Text("Rebirths: $rebirths"),
                trailing: ElevatedButton(onPressed: doRebirth, child: Text("reb")),
              ),
              Divider(),
              Text("Prestige", style: TextStyle(fontSize: 20, color: Colors.pinkAccent)),
              if (rebirths >= 10)
                ListTile(
                  title: Text("Prestige unlocked"),
                  subtitle: Text("Prestiges: $prestiges"),
                  trailing: ElevatedButton(onPressed: doPrestige, child: Text("pres")),
                )
              else
                ListTile(title: Text("Prestige locked (need 10 rebirths)")),
            ],
          ),
        ),
        body: SingleChildScrollView(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Card(
                  color: Colors.black54,
                  margin: EdgeInsets.all(12),
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text("Coins: ${coins.toInt()}",
                            style: TextStyle(fontSize: 30, color: Colors.amber)),
                        SizedBox(height: 10),
                        Text("Tap Power = $tapPower | Auto Power = $autoPower"),
                        Text("Tap Gain = ${tapGain.toStringAsFixed(2)}"),
                        Text("Auto/sec = ${autoPerSec.toStringAsFixed(2)}"),
                        SizedBox(height: 10),
                        Text("Rebirths = $rebirths | Prestiges = $prestiges",
                            style: TextStyle(color: Colors.pinkAccent)),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20),
                Card(
                  color: Colors.blueGrey.shade900,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: ElevatedButton(
                      onPressed: tapCoin,
                      style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(horizontal: 60, vertical: 20),
                          backgroundColor: Colors.amber),
                      child: Text("+${tapGain.toInt()}",
                          style: TextStyle(fontSize: 32, color: Colors.black)),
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
}
