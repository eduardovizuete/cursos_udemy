# Sección 6: Recursividad

## Codigo fuente

```c++
Lección "Recursividad Nivel Básico"

//basic Void Recursion

void countdown(int number) {

    cout << endl << number;

    if (number > 0)

        countdown(number - 1);

    else

        cout << endl << "BOOM";

}

Lección "Recursividad Nivel Medio"

//medium Type Recursion

int factorialRecursion(int number) {

    if (number > 1) number = number * factorialRecursion(number - 1);

    return number;

}

Lección "Recursividad Nivel Avanzado (Torres de Hanoi explicado al detalle)"

//advanced Recursion

void hanoi(int n, int source, int dest, int aux) {

    if (n > 0) {

        hanoi(n - 1, source, aux, dest);

        cout << endl << "Disk from postition " << source << " to " << dest;

        hanoi(n - 1, aux, dest, source);

    }

}

hanoi(10, 1, 3, 2);
    
```

## Tarea

El enunciado es sencillo, pero si se trata de tu primera función recursiva quizás te tome algo de tiempo, eso no debe preocuparte, de hecho sólo cuando algo te supone un reto es cuando realmente creces como programador

¿Qué lenguaje usaste y por qué?

Java

¿Qué fallos tuviste que corregir?

Considerar números negativos

¿Cuál es el código final que has desarrollado?

``` C++
public class MultiplicacionRecursiva {

    public static int multiplicar(int a, int b) {
        // Caso base: si b es 0, el resultado es 0
        if (b == 0) {
            return 0;
        }
        // Si b es negativo, invierte el signo
        if (b < 0) {
            return -multiplicar(a, -b);
        }
        // Caso recursivo: suma a y reduce b
        return a + multiplicar(a, b - 1);
    }

    public static void main(String[] args) {
        // Ejemplo de uso
        System.out.println(multiplicar(5, 3));  // Salida: 15
        System.out.println(multiplicar(5, -3)); // Salida: -15
        System.out.println(multiplicar(0, 3));  // Salida: 0
    }
}
```