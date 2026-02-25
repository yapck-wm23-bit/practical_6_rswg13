import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' as intl;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(

        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {

  //declare local variables
  double _loanAmount = 0.0;
  double _netIncome = 0.0;
  double _interestRate = 0.0;
  int _loanPeriod = 1;
  bool _hasGuarantor = false;
  int _carType = 1; //1 = new, 2 = used
  double _repaymentAmount = 0.0;
  String _repaymentOutput = '';
  final _years = [1, 2, 3, 4, 5, 6, 7, 8, 9];

  //controllers
  final _loanAmountCtrl = TextEditingController();
  final _netIncomeCtrl = TextEditingController();
  final _interestRateCtrl = TextEditingController();

  //set focus
  final _myFocusNode = FocusNode();

  //format output with currency symbol of Malaysia
  final myCurrency = intl.NumberFormat('#,##0.00', 'ms_MY');

  //form controller
  final _formKey = GlobalKey<FormState>();

  void myAlertDialog() {
    AlertDialog eligibilityAlertDialog = AlertDialog(
      title: const Text('Eligibility'),
      content: const Text('You are not eligible for this loan.'
          'Get a guarantor to proceed'),
      actions: [
        TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text('OK'))
      ],
    );
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return eligibilityAlertDialog;
      },
    );
  }

  void _calculateRepayment() {
    _loanAmount = double.parse(_loanAmountCtrl.text);
    _netIncome = double.parse(_netIncomeCtrl.text);
    _interestRate = double.parse(_interestRateCtrl.text);
    var interest = _loanAmount * _loanPeriod * (_interestRate / 100);
    _repaymentAmount = (_loanAmount + interest) / (_loanPeriod * 12);
    bool eligible = _netIncome * 0.3 >= _repaymentAmount;

    if (eligible || _hasGuarantor) {
      setState(() {
        _repaymentOutput = 'Repayment Amount : '
            '${myCurrency.currencySymbol} '
            '${myCurrency.format(_repaymentAmount)} \n'
            'Eligibility : ${eligible ? 'Eligible' : 'NotEligible'}';
      });
  }else{
    myAlertDialog();
  }
}

@override
void dispose() {
    // TODO: implement dispose
  super.dispose();
  _loanAmountCtrl.dispose();
  _netIncomeCtrl.dispose();
  _interestRateCtrl.dispose();
}

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(

        backgroundColor: Theme.of(context).colorScheme.inversePrimary,

        title: Text(widget.title),
      ),
      body: Form(
        key: _formKey,
        child: Center(
          child: Column(
            mainAxisAlignment: .center,
            children: [
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Loan Amount'
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                controller: _loanAmountCtrl,
                focusNode: _myFocusNode,
                validator: (value){
                  if(value == null || value.isEmpty) {
                    return 'Please enter loan amount';
                  } return null;
                },
              ),
              TextFormField(
                decoration: const InputDecoration(
                    labelText: 'Net Income'
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                controller: _netIncomeCtrl,
                validator: (value){
                  if(value == null || value.isEmpty) {
                    return 'Please enter net income';
                  } return null;
                },
              ),
              DropdownButtonFormField(
                initialValue: _loanPeriod,
                  items: _years.map((int item){
                    return DropdownMenuItem(
                      value: item,
                        child: Text('$item year(s)'),
                    );
                  }).toList(),
                  onChanged: (int? item){
                    setState(() {
                      _loanPeriod = item!;
                    });
                  },
                validator: (value){
                  if (value == 0) {
                    return 'Please select an option';
                  }
                  return null;
                },
                decoration: const InputDecoration(
                  labelText: 'Select laon period (year)'
                ),
              ),
              DropdownButtonFormField(
                initialValue: _loanPeriod,
                items: _years.map((int item){
                  return DropdownMenuItem(
                    value: item,
                    child: Text('$item year(s)'),
                  );
                }).toList(),
                onChanged: (int? item){
                  setState(() {
                    _loanPeriod = item!;
                  });
                },
                validator: (value){
                  if (value == 0) {
                    return 'Please select an option';
                  }
                  return null;
                },
                decoration: const InputDecoration(
                    labelText: 'Select laon period (year)'
                ),
              ),
              TextFormField(
                decoration: const InputDecoration(
                    labelText: 'Interest Rate (%)'
                ),
                keyboardType: TextInputType.numberWithOptions(
                  decimal: true,
                  signed: false
                ),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                controller: _loanAmountCtrl,
                focusNode: _myFocusNode,
                validator: (value){
                  if(value == null || value.isEmpty) {
                    return 'Please enter interest rate';
                  } return null;
                },
              ),
              CheckboxListTile(
                  value: _hasGuarantor,
                  title: const Text('I have a guarantor'),
                  onChanged: (value){
                    setState(() {
                      _hasGuarantor = value!;
                    });
                  },
              ),
              const Align(
                alignment: .centerLeft,
                child: Text('Car Type',
                textDirection: .ltr,),
              ),
              RadioGroup(
                groupValue: _carType,
                  onChanged: (value) {
                  setState(() {
                    _carType = value!;
                  });
                  },
                  child: Column(
                    children: [
                      RadioListTile(value: 1, title: Text('New')),
                      RadioListTile(value: 2, title: Text('Used')),
                    ],
                  ),
              ),
              Text(_repaymentOutput),
              ElevatedButton(
                  onPressed: () {
                    if(_formKey.currentState!.validate()){
                      _calculateRepayment;
                    }
                  },
                  child: Text('Calculate'))
            ],
          ),
        ),
      ),
    );
  }
}
