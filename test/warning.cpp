/* Draws a warning from every compiler's set: a conversion that may lose data. */
short narrowed(int value);

short narrowed(int value)
{
    short result = value;
    return result;
}
