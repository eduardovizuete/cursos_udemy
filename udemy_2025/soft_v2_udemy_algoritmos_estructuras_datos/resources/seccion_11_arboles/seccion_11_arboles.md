# Sección 11: arboles

## Codigo fuente

```c++
Lección "Lógica de un árbol, características y ventajas"

struct BTREE {

    int number;

    struct BTREE* l;

    struct BTREE* r;

};     

struct BTREE* tree = NULL;



void callMenuTree() {

    int option;

    do {

        cout << endl << endl << "Manager of tree:" << endl;

        cout << "1 - show tree." << endl;

        cout << "2 - add node." << endl;

        cout << "3 - search node." << endl;

        cout << "4 - create default tree." << endl;

        cout << "5 - remove node." << endl;

        cout << "6 - exit." << endl;

        cout << "Type the option: ";

        cin >> option;

    } while (option < 1 || option > 6);



    switch (option) {

    case 1: showTree(); break;

    case 2: addNodeTree(); break;

    case 3: searchNode(); break;

    case 4: createDefaultTree(); break;

    case 5: removeNode(); break;

    case 6: break;

    }

}





Lección "Insertar Nodo Ordenado"

void insertNodeTree(int number) {

    struct BTREE* node = new BTREE[1];

    node->number = number;

    node->l = NULL;

    node->r = NULL;



    if (tree == NULL) tree = node;

    else {

        struct BTREE* aux = tree;

        struct BTREE* prev;

        prev = aux;

        while (aux) {

            prev = aux;

            if (number < aux->number) aux = aux->l;

            else aux = aux->r;

        }



        if (number < prev->number) prev->l = node;

        else  prev->r = node;

    }

}



void addNodeTree() {

    int number;

    cout << "Type a number: ";

    cin >> number;

    insertNodeTree(number);



    callMenuTree();

}



void createDefaultTree() {

    insertNodeTree(5);

    insertNodeTree(4);

    insertNodeTree(9);

    insertNodeTree(-2);

    insertNodeTree(8);

    insertNodeTree(0);

    insertNodeTree(3);

    insertNodeTree(6);



    callMenuTree();

}





Lección "Métodos para mostrar nodos (INORDEN, POSTORDEN y PREORDEN)"



void showTreeInorden(struct BTREE *aux){

    if (aux) {

        showTreeInorden(aux->l);

        cout << aux->number << " ";

        showTreeInorden(aux->r);

    }

}



void showTreePreorden(struct BTREE* aux) {

    if (aux) {

        cout << aux->number << " ";

        showTreePreorden(aux->l);

        showTreePreorden(aux->r);

    }

}



void showTreePostorden(struct BTREE* aux) {

    if (aux) {

        showTreePostorden(aux->l);

        showTreePostorden(aux->r);

        cout << aux->number << " ";

    }

}



void showTree() {

    int option;

    do {

        cout << endl << endl << "Select an option:" << endl;

        cout << "1 - Inorden." << endl;

        cout << "2 - Preorden." << endl;

        cout << "3 - Postorden." << endl;

        cout << "Type the option: ";

        cin >> option;

    } while (option < 1 || option > 3);



    switch (option) {

    case 1:

        cout << endl << endl << "TREE SHOWED INORDEN" << endl;

        showTreeInorden(tree);

        cout << endl << endl;

        break;



    case 2:

        cout << endl << endl << "TREE SHOWED PREORDEN" << endl;

        showTreePreorden(tree);

        cout << endl << endl;

        break;



    case 3:

        cout << endl << endl << "TREE SHOWED POSTORDEN" << endl;

        showTreePostorden(tree);

        cout << endl << endl;

        break;

    }



    callMenuTree();

}





Lección "Búsqueda de un nodo"

void searchNodeTree(int number, bool remove) {



    int rounds;

    struct BTREE* searching = tree;

    struct BTREE* prev = NULL;



    for (rounds = 0; searching ; rounds++) {

        if (number == searching->number) break;

        else prev = searching;



        if (number < searching->number) searching = searching->l;

        else searching = searching->r;

    }



    if (searching == NULL) cout << endl << "Node " << number << " not found" << endl;

    else {

        if (!remove) cout << endl << "Node " << number << " found after " << rounds + 1 << " rounds";

        else removeNodeTree(searching, prev);

    }

    callMenuTree();

}



void searchNode() {

    int number;

    cout << "What number do you want to search?: ";

    cin >> number;



    searchNodeTree(number, false);

}



void removeNode() {

    int number;

    cout << "What number do you want to remove?: ";

    cin >> number;

    searchNodeTree(number, true);

}



Lección "Eliminar un nodo"

void removeNodeTree(struct BTREE*aux, struct BTREE* prev) {



    if (aux) {

        removeNodeTree(aux->l, aux);

        removeNodeTree(aux->r, aux);

        cout << endl << "Deleted Node: " << aux->number << endl;



        if (prev) {

            if (aux->number < prev->number) prev->l = NULL;

            else prev->r = NULL;

        }



        if (aux == tree) tree = NULL;

        delete aux;

    }

}
```

## Tarea

¿Qué funcionalidad podrias añadir a las ya existentes? ¿En qué lenguaje está el código que compartes?

En mi caso voy a compartir el código en C++ para contar cuántos nodos tiene un árbol



int countNodes(struct BTREE* aux, int nodes){

    if (aux->l) nodes = countNodes(aux->l, nodes + 1);

    if (aux->r)nodes = countNodes(aux->r, nodes + 1);

    return nodes;

}



a esta función habría que invocarla enviandole como parametro el puntero raiz y un 0

SUPER RETO DEL CURSO: traduce a código el algoritmo de optimización de un arbol con balance de nodos. Yo te indicaré el pseudocódigo ^^

1- contar cuántos elementos tiene el arbol binario

2- crear un array dinámico global con tantos elementos como nodos han sido contabilizados en el paso anterior

3- volver a recorrer el arbol insertando cada elemento que se halla en una posicion diferente del array. Al finalizar este paso tendremos todos los nodos del arbol en un array,logicamente sin ordenar

4- ordenamos el array con algun algoritmo de ordenación. Mi favorito es byJJ, ya saben, creado por mí y más que algunos de los más famosos!! :)



LLegados a este punto ya tenemos en un array ordenado todos los nodos, ahora toca insertarlos de nuevo uno a uno en un arbol con una logica que permita tenerlo totalmente balanceado. Vamos con esta parte mediante una funcion recursiva





funcionrecursiva (parametros: un array de X elementos)

      se inserta en el arbol el elemento que este en la posicion de en medio del array (si tiene 7 posiciones sería la tercera, si tiene 10 posiciones sería la quinta)

      si a la derecha del elemento enviado quedan más posiciones, se manda a analizar a esta misma funcion recursiva el subarray correspondiente de elementos que quedan a la derecha

      si a la izquierda del elemento enviado quedan más posiciones, se manda a analizar a esta misma funcion recursiva el subarray correspondiente de elementos que quedan a la izquierda



## Referencias
