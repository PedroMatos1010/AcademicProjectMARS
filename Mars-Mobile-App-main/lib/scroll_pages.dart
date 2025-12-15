import 'package:flutter/material.dart';
import 'package:mars_app/main.dart';

import 'loginPages/login.dart';
import 'registerPages/Register.dart';

class ScrollPages extends StatefulWidget {
  const ScrollPages({super.key});

  @override
  _ScrollPagesState createState() => _ScrollPagesState();
}

class _ScrollPagesState extends State<ScrollPages> {
  final PageController _pageController = PageController();
  int _paginaAtual = 0;

  final List<Map<String, String>> _paginas = [
    {
      'titulo': 'Make\nYour Own',
      'imagem': 'assets/images/WelcomePages/HalfStar_Welcome.png',
    },
    {
      'titulo': 'Enter the realm of your school',
      'imagem': 'assets/images/WelcomePages/Events_Welcome.png',
    },
    {
      'titulo': 'Login',
      'imagem': 'assets/images/WelcomePages/Events_Welcome.png',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _paginaAtual = index;
              });
            },
            children:
            _paginas.map((pagina) {
              final pageIndex = _paginas.indexOf(pagina);
              return PageContent(pagina: pagina, index: pageIndex);
            }).toList(),
          ),
          IndicatorsWidget(
            paginaAtual: _paginaAtual,
            pageCount: _paginas.length,
          ),
          ButtonsWidget(
            pageController: _pageController,
            paginaAtual: _paginaAtual,
            pageCount: _paginas.length,
          ),
          if (_paginaAtual !=
              2)
            TitleWidget(pagina: _paginas[_paginaAtual], index: _paginaAtual),
          if (_paginaAtual == 2)
            const LoginRegisterWidget(),
        ],
      ),
    );
  }
}


class PageContent extends StatelessWidget {
  final Map<String, String> pagina;
  final int index;

  const PageContent({super.key, required this.pagina, required this.index});

  @override
  Widget build(BuildContext context) {
    double imageTopPadding = 0.0;
    double imageHeightFactor = 1.0;
    MainAxisAlignment imageMainAxisAlignment =
        MainAxisAlignment.center;

    if (index == 1) {
      imageTopPadding = MediaQuery.of(context).size.height * 0.00;
      imageHeightFactor = 0.6;
      imageMainAxisAlignment =
          MainAxisAlignment.start;
    }

    return Container(
      child: Column(
        mainAxisAlignment: imageMainAxisAlignment,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          if (pagina['imagem'] != null &&
              index != 2)
            Padding(
              padding: EdgeInsets.only(top: imageTopPadding),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * imageHeightFactor,
                child: Image.asset(
                  pagina['imagem']!,
                  fit: BoxFit.contain,
                  width: double.infinity,
                ),
              ),
            ),
        ],
      ),
    );
  }
}


class LoginRegisterWidget extends StatelessWidget {
  const LoginRegisterWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: MediaQuery.of(context).size.height * 0.2,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: MediaQuery.of(context).size.width * 0.08,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            GestureDetector(
              onTap: () {

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => LoginPage(),
                  ),
                );
              },
              child: SizedBox(
                width: double.infinity,
                child: Text(
                  'Login',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: MediaQuery.of(context).size.width * 0.14,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.left,
                ),
              ),
            ),
            SizedBox(height: MediaQuery.of(context).size.height * 0.03),

            ElevatedButton(
              onPressed: () {

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => RegisterPage(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                padding: EdgeInsets.symmetric(
                  horizontal: MediaQuery.of(context).size.width * 0.3,
                  vertical: MediaQuery.of(context).size.height * 0.02,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
              child: Text(
                'Register',
                style: TextStyle(
                  fontSize: MediaQuery.of(context).size.width * 0.05,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: MediaQuery.of(context).size.height * 0.02),
            TextButton(
              onPressed: () {

              },
              child: Text(
                'Are you an Admin?\nLogin Here',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.blue,
                  fontSize: MediaQuery.of(context).size.width * 0.04,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class TitleWidget extends StatelessWidget {
  final Map<String, String> pagina;
  final int index;

  const TitleWidget({super.key, required this.pagina, required this.index});

  @override
  Widget build(BuildContext context) {
    if (index == 1) {

      return Positioned(
        bottom: MediaQuery.of(context).size.height * 0.15,
        left: 0,
        right: 0,
        child: Padding(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).size.width * 0.04,
            bottom: MediaQuery.of(context).size.width * 0.1,
            left: MediaQuery.of(context).size.width * 0.04,
            right: MediaQuery.of(context).size.width * 0.04,
          ),
          child: Text(
            pagina['titulo']!,
            style: Theme.of(context).textTheme.displayLarge?.copyWith(
              fontWeight: FontWeight.w800,
              fontSize: MediaQuery.of(context).size.width * 0.12,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      );
    } else {

      return Positioned(
        top: MediaQuery.of(context).size.height * 0.10,
        left: 0,
        right: 0,
        child: Padding(
          padding: EdgeInsets.all(MediaQuery.of(context).size.width * 0.04),
          child: Text(
            pagina['titulo']!,
            style: Theme.of(context).textTheme.displayLarge?.copyWith(
              fontWeight: FontWeight.w800,
              fontSize: MediaQuery.of(context).size.width * 0.17,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      );
    }
  }
}


class IndicatorsWidget extends StatelessWidget {
  final int paginaAtual;
  final int pageCount;
  const IndicatorsWidget({
    super.key,
    required this.paginaAtual,
    required this.pageCount,
  });

  @override
  Widget build(BuildContext context) {
    Alignment alignment = Alignment.bottomCenter;
    double? left;
    double? right;

    if (paginaAtual == 2) {
      alignment = Alignment.bottomCenter;
      left = 0;
      right = 0;
    } else {
      alignment = Alignment.bottomLeft;
      left =
          MediaQuery.of(context).size.width *
              0.05;
      right = null;
    }

    return Positioned(
      left: left,
      right: right,
      bottom: MediaQuery.of(context).size.width * 0.12,
      child: Align(
        alignment: alignment,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF131313).withOpacity(0.69),
            borderRadius: BorderRadius.circular(30),
          ),
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).size.width * 0.04,
            bottom: MediaQuery.of(context).size.width * 0.04,
            left: MediaQuery.of(context).size.width * 0.05,
            right: MediaQuery.of(context).size.width * 0.05,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: List.generate(pageCount, (index) {
              final isActive = paginaAtual == index;
              final indicatorSize = MediaQuery.of(context).size.width * 0.028;
              final activeIndicatorSize = indicatorSize * 1.4;
              return Container(
                width: isActive ? activeIndicatorSize : indicatorSize,
                height: isActive ? activeIndicatorSize : indicatorSize,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                  color: isActive ? Colors.transparent : Colors.transparent,
                  border: Border.all(
                    color:
                    isActive
                        ? Colors.white.withOpacity(0.6)
                        : Colors.transparent,
                    width: 0.8,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.all(isActive ? 2.4 : 0),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color:
                      isActive
                          ? const Color(0xFF1E1E1E)
                          : Colors.white.withOpacity(0.3),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}


class ButtonsWidget extends StatelessWidget {
  final PageController pageController;
  final int paginaAtual;
  final int pageCount;
  const ButtonsWidget({
    super.key,
    required this.pageController,
    required this.paginaAtual,
    required this.pageCount,
  });

  @override
  Widget build(BuildContext context) {

    double? buttonsLeft;
    double? buttonsRight;
    MainAxisAlignment buttonsMainAxisAlignment = MainAxisAlignment.spaceAround;
    EdgeInsets buttonsPadding = EdgeInsets.all(
      MediaQuery.of(context).size.width * 0.08,
    );
    List<Widget> buttons = [];

    if (paginaAtual == 2) {

      buttonsLeft =
          MediaQuery.of(context).size.width *
              0.04;
      buttonsRight = null;
      buttonsMainAxisAlignment =
          MainAxisAlignment.start;
      buttonsPadding = EdgeInsets.only(
        bottom: MediaQuery.of(context).size.width * 0.08,
        left: MediaQuery.of(context).size.width * 0.04,
        right: MediaQuery.of(context).size.width * 0.04,
      );
      buttons.add(
        ElevatedButton(
          onPressed: () {
            pageController.previousPage(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(
              0xFF1E1E1E,
            ),
            foregroundColor: Colors.white,
            shape: const CircleBorder(),
            padding: EdgeInsets.symmetric(
              horizontal: MediaQuery.of(context).size.width * 0.09,
              vertical: MediaQuery.of(context).size.width * 0.07,
            ),
          ),
          child: Center(
            child: Padding(
              padding: EdgeInsets.only(
                right: MediaQuery.of(context).size.width * 0.01,
              ),
              child: Transform.rotate(
                angle: 180 * 3.1415926535 / 180,
                child: Image.asset(
                  'assets/images/arrowWhite.png',
                  fit: BoxFit.contain,
                  width: MediaQuery.of(context).size.width * 0.06,
                  height: MediaQuery.of(context).size.width * 0.06,
                ),
              ),
            ),
          ),
        ),
      );
    } else {
      buttonsLeft =
      null;
      buttonsRight = 0;
      buttonsMainAxisAlignment = MainAxisAlignment.spaceAround;
      buttonsPadding = EdgeInsets.all(MediaQuery.of(context).size.width * 0.08);
      buttons.addAll([
        if (paginaAtual > 0)
          ElevatedButton(
            onPressed: () {
              pageController.previousPage(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E1E1E),
              foregroundColor: Colors.white,
              shape: const CircleBorder(),
              padding: EdgeInsets.symmetric(
                horizontal: MediaQuery.of(context).size.width * 0.09,
                vertical: MediaQuery.of(context).size.width * 0.07,
              ),
            ),
            child: Center(
              child: Padding(
                padding: EdgeInsets.only(
                  right: MediaQuery.of(context).size.width * 0.01,
                ),
                child: Image.asset(
                  'assets/images/arrowWhite.png',
                  fit: BoxFit.contain,
                  width: MediaQuery.of(context).size.width * 0.06,
                  height: MediaQuery.of(context).size.width * 0.06,
                ),
              ),
            ),
          ),
        if (paginaAtual < pageCount - 1)
          ElevatedButton(
            onPressed: () {
              pageController.nextPage(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: const Color.fromARGB(255, 0, 0, 0),
              shape: const CircleBorder(),
              padding: EdgeInsets.symmetric(
                horizontal: MediaQuery.of(context).size.width * 0.07,
                vertical: MediaQuery.of(context).size.width * 0.07,
              ),
            ),
            child: Center(
              child: Padding(
                padding: EdgeInsets.only(
                  left: MediaQuery.of(context).size.width * 0.01,
                ),
                child: Image.asset(
                  'assets/images/arrow.png',
                  fit: BoxFit.contain,
                  width: MediaQuery.of(context).size.width * 0.06,
                  height: MediaQuery.of(context).size.width * 0.06,
                ),
              ),
            ),
          ),
      ]);
    }

    return Positioned(
      left: buttonsLeft,
      right: buttonsRight,
      bottom: 0,
      child: Padding(
        padding: buttonsPadding,
        child: Row(
          mainAxisAlignment:
          buttonsMainAxisAlignment,
          children: buttons,
        ),
      ),
    );
  }
}