#define STDIN_FD  0
#define STDOUT_FD 1

/* Aloca um buffer com 10 bytes.*/
char buffer[10];

int main()
{
    /* Lê uma string da entrada padrão */
    int n = read(STDIN_FD, (void*) buffer, 10);

    int digit2Number1 = (buffer[0] - '0') * 10;
    int digit1Number1 = buffer[1] - '0';

    char operator = buffer [3];

    int digit2Number2 = (buffer[5] - '0') * 10;
    int digit1Number2 = buffer[6] - '0';

    int number1 = digit2Number1 + digit1Number1;
    int number2 = digit2Number2 + digit1Number2;

    int resultNumber;

    switch (operator)
    {
    case '+':
            resultNumber = number1 + number2;
        break;
    case '-':
            resultNumber = number1 - number2;
        break;
    case '*':
            resultNumber = number1 * number2;
        break;
    case '/':
            resultNumber = number1 / number2;
        break;
    default:
        break;
    }

    char result[5] = "00000";

    int base = 10;

    for (int i = 4; i >= 0; i--) {
        int aux = 1;
        int exponentModule = -(i - 4);
        for (int index = 0; index < exponentModule ; index++) {
            aux = aux * base;
        }
        result[i] = ((resultNumber/aux) % 10) + '0';
    }

    result[5] = '\n';

    /* Imprime a string lida e os dois caracteres adicionados na saída padrão. */
    write(STDOUT_FD, (void*) result, n+1);

    return 0;
}