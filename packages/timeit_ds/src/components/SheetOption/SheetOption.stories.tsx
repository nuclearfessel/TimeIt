import type { Meta, StoryObj } from '@storybook/react-vite';
import { SheetOption } from './SheetOption';

const meta = {
  title: 'Components/SheetOption',
  component: SheetOption,
  tags: ['autodocs'],
} satisfies Meta<typeof SheetOption>;

export default meta;
type Story = StoryObj<typeof meta>;

export const Default: Story = {};
