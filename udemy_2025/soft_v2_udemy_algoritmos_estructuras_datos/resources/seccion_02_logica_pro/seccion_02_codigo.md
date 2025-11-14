# Secccion 2 

## Codigo fuente

```c++
Lección "Desarrollo de Lógica de Programación"

int subAlg(int a, int b) {

    int value = 0;

    while (a > b) {

        b++;

        value++;

    }

    return value;

}



Lección "Ejercicios (incluye consejos de Buenas Prácticas)"

int mulAlg(int a, int b) {

    int value = 0;

    while (a) {

        a--;

        value += b;

    }

    return value;

}



Lección "Ejercicios (incluye consejos sobre Cómo aprender de otros)"

int divAlg(int a, int b) {

    int value = 0;

    while (a>=b) {

        value++;

        a -= b;

    }

    cout << "15 / 3 = " << value << "(" << a <<  ")" << endl;

    return value;

}



Lección "Ejercicios"

int powAlg(int a, int b) {

    int value = 1;

    while (b) {

        value *=a;

        b--;

    }

    return value;

}



int facAlg(int a) {

    int value = 1;

    for (int i = 1; i <= a; i++) {

        value *= i;

    }

    return value;

}





Lección "Optimización de un Algoritmo"

void verifyPrime(int number) {

    bool prime = true;

    for (int i = 2; i <= number/2 && prime; i++) {

        if (number % i == 0) prime = false;

    }

    if (prime) cout << number << " is prime" << endl;

    else cout << number << " is not prime" << endl;

}



Lección "Algoritmo para Numeros Perfectos"

void verifyPerfect(int number) {

    int value = 0;

    for (int i = 1; i < number; i++) {

        if (number % i == 0) value += i;

    }

    if (value == number) cout << number << " is perfect" << endl;

    else cout << number << " is not perfect" << endl;

}



Lección "Como depurar un algoritmo (Debugging)"

void verifyFriends(int a, int b) {

    int sumA = 0;

    for (int i = 1; i <= a/2; i++) {

        if (a % i == 0)

            sumA += i;

    }



    int sumB = 0;

    for (int i = 1; i <= b/2; i++) {

        if (b % i == 0)

            sumB += i;

    }

    if ((a==sumB)&&(b==sumA))cout << a << " and " <<b << " are friends" << endl;

    else cout << a << " and " << b << " are not friends" << endl;

}

```

## Tarea

Escribe el código que permita comprobar si un número es guay o no.

¿En qué lenguaje lo has desarrollado?

Cualquier lenguaje es válido. Esto es lo bueno de este curso, que no dependemos de un solo lenguaje :)

¿Cuál es tu código?

Yo lo he desarrollado en C++. Aquí tienes mi código


``` C++
void main(){



int number = 15;

int value = 0;

bool guay = false;



for (int i=1; i<number && guay == false; i++){

value += i;

if (value == number) guay = true;

}



if (guay) cout << number << " is a guay number";

else cout << number << " is not a guay number";

}
```
