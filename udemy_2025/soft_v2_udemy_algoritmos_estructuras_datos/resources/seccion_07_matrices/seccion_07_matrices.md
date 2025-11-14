# Sección 7: Matrices

## Codigo fuente

```c++
Lección "Matrices Estáticas. Ejemplos reales de uso"



void staticMA() {

    int ma[9][3];

    for (int i = 0; i < 9; i++) {

        for (int j = 0; j < 3; j++) {

            ma[i][j] = potAlg(i + 1, j + 1);

            cout << ma[i][j] << "\t";

        }

        cout << endl;

    }

}



Lección "Manejos de índices de matrices (Ejercicio)"



void showMA3x3(int ma[3][3]) {

    for (int i = 0; i < 3; i++) {

        for (int j = 0; j < 3; j++) {

            cout << ma[i][j] << "\t";

        }

        cout << endl;

    }

}



void multMA() {

    int a[3][3] = { {3,1,-2}, {0,4,2}, {7,5,1} };

    int b[3][3] = { {-1,0,8}, {3,6,9}, {0,0,3} };

    int c[3][3] = { 0 };



    showMA3x3(a);

    cout << "\tx\n";

    showMA3x3(b);



    cout << "\t=\n";

    for (int i = 0; i < 3; i++) {

        for (int j = 0; j < 3; j++) {

            c[i][j] = a[i][0] * b[0][j] + a[i][1] * b[1][j] + a[i][2] * b[2][j];

        }

    }

    showMA3x3(c);

}



Lección "Matrices Dinámicas"



void dinamicMA() {



    int rows;

    cout << "\nSet the number of rows: ";

    cin >> rows;



    int **ma = new int*[rows];

    int *columns = new int[rows];



    for (int i = 0; i < rows; i++) {

        cout << "\nSet the number of columns for the row " << i+1 << ": ";

        cin >> columns[i];

        ma[i] = new int[columns[i]];

    }



    for (int i = 0; i < rows; i++) {

        for (int j = 0; j < columns[i]; j++) {

            ma[i][j] = potAlg(i + 1, j + 1);

            cout << ma[i][j] << "\t";

        }

        cout << endl;

    }



    for (int i = 0; i < rows; i++) delete[] ma[i];

    delete[] columns;

    delete[] ma;



}
    
```

## Tarea

Debes crear un array con 12 elementos, uno por cada mes del año

Cada elemento debe tener a su vez un array con tantos elementos como días tenga dicho mes. Es decir, la posicion 0 del array, que correspondería a enero, debería tener 31 elementos para los 31 días correspondientes

Finalmente cada uno de esos elementos debe contener un puntero a un struct del siguiente tipo



    struct SCHEDULE{

        char task[50];

        struct SCHEDULE* next;

    };



Ese struct constituiría el inicio de la lista de tareas que habría en cada día de la agenda. ¿Quieres saber lo que es una lista? Eso lo veremos en la siguiente sección, por el momento no te preocupes, solo trata de hacer la matriz correspondiente, recuerda: un array estático de 12 elmentos, y cada uno de ellos con su array dinámico de tantos elementos como días para el mes asociado

¿En qué lenguaje lo hiciste? Si usaste otro lenguaje no te preocupes si no existe la opcion de crear estructuras de datos de tipo struct :)

lo importante del ejercicio es la matriz

En mi caso lo hice con C++, pero recuerda que se puede hacer con otros lenguajes

¿Qué código desarrollaste para crear la matriz?

``` C++
void calendar() {



//primero creamos el tipo de datos que almacenara cada posicion del array, en este caso la matriz no sera de int, ni de float, ni de bool, sea de tipo struct, ¿recuerdas el video de estructuras de datos donde lo expliqué? :)

    struct SCHEDULE{

        char task[50];

        struct SCHEDULE* next;

    };

 

//aunque la matriz sea de 2 dimensiones, en el caso de C++ cada elemento tendrá el inicio de una LISTA dinámica, la cual comienza con un puntero, por eso hay 3 asteriscos, 2 para indicar las 2 dimensiones y el tercero para indicar el puntero que hay dentro de cada casilla de las 2 dimensiones.

    struct SCHEDULE***calendar = new struct SCHEDULE**[12]; //array de punteros declarado de forma estatica con 12 elementos

    int nDays;



//para cada posicion vamos a asignar de forma dinámica el array correspondiente con tantos elementos como días tenga dicho mes

    for (int i = 0; i < 12; i++) {

        switch (i) {

            case 1: case 3:  case 5: case 7: case 8: case 10: case 12 : nDays = 31; break;

            case 4: case 6: case 9:  case 11: nDays = 30; break;

            default: nDays = 28;

        }

        calendar[i] = new struct SCHEDULE*[nDays];

       

       //finalmente cada elmento de cada día lo pongo en NULL, cuando se añadira una primera tarea a la agenda se cambiaria el valor de NULL y se pondria el nuevo elemento de tipo struct SCHEDULEque se haya creado. Si has usado otro lenguaje no te preocupes por estas características concretas de C++, lo importante era crear la matriz usando la reserva estática para los meses y dinámica para los días

        for (int j = 0; j < nDays; j++) calendar[i][j] = NULL;

    }

}
```

## Referencias

    Matrix calculator
    https://matrixcalc.org/es/